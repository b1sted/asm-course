# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

"""Style and lint checks for the asm-course repository.

The script implements the machine-checkable rules from CODE_STYLEGUIDE.md:

* NASM: no tabs/CRLF, 100 columns, mandatory ``default rel``, four-space
  indentation of data and instructions, labels in column 0, explicit memory
  operand size where it cannot be inferred, and the GNU-stack note;
* C99: SPDX header, no tabs/CRLF, 100 columns, clang-format, strict syntax
  check with ``-std=c99 -Wall -Wextra -Werror -pedantic`` and include guards;
* Markdown: ``define`` shortcode rules and banned wording from STYLEGUIDE.md.

Files that intentionally demonstrate undefined behaviour (``*_bad.c``,
``ub_*.c``) and compiler-extension files (``ext_*.c``) are exempt from the
strict C99 build/flags checks, as required by the style guide.

Usage:
    python3 tests/lint_style.py [--root PATH] [--no-clang-format]
                                [--no-cppcheck] [--quiet]

Exit status is 1 when at least one rule is violated.
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

EXCLUDED_DIRS = {
    ".git",
    ".cache",
    ".idea",
    ".vscode",
    "__pycache__",
    "build",
    "node_modules",
    "out",
    "public",
    "resources",
    "vendor",
}

ASM_SUFFIXES = {".asm", ".inc"}
C_SUFFIXES = {".c", ".h"}
MARKDOWN_SUFFIXES = {".md"}
MAX_LINE_LENGTH = 100
MAX_LINE_LENGTH_SUFFIXES = ASM_SUFFIXES | C_SUFFIXES

LABEL_RE = re.compile(r"^[A-Za-z_.$?@~][A-Za-z0-9_.$?@~]*:")
SECTION_RE = re.compile(r"^section\s+([^\s]+)")
GLOBAL_RE = re.compile(r"^(global|extern)\b")
DEFAULT_REL_RE = re.compile(r"^default\s+rel\b", re.MULTILINE)
GNU_STACK_RE = re.compile(
    r"^section\s+\.note\.GNU-stack\s+noalloc\s+noexec\s+nowrite\s+progbits\b",
    re.MULTILINE,
)
GNU_STACK_MARKER = "; lint:allow-missing-gnu-stack"
SIZE_RE = re.compile(
    r"\b(?:byte|word|dword|qword|tword|oword|yword|zword)\b", re.IGNORECASE
)
REGISTER_RE = re.compile(
    r"^(?:"
    r"%?[re]?(?:ax|bx|cx|dx|si|di|bp|sp)"
    r"|r(?:[89]|1[0-5])[dwb]?"
    r"|[abcd][lh]"
    r"|(?:xmm|ymm|zmm)\d+"
    r"|st\d*"
    r"|rip|eip"
    r")$",
    re.IGNORECASE,
)
MEMORY_INSTRUCTIONS = {
    "adc",
    "add",
    "and",
    "bt",
    "bts",
    "btr",
    "btc",
    "call",
    "cmov",
    "cmp",
    "cmpxchg",
    "dec",
    "div",
    "idiv",
    "imul",
    "inc",
    "jmp",
    "mov",
    "movsx",
    "movsxd",
    "movzx",
    "mul",
    "neg",
    "not",
    "or",
    "pop",
    "push",
    "rcl",
    "rcr",
    "rol",
    "ror",
    "sar",
    "sbb",
    "shl",
    "shr",
    "sub",
    "test",
    "xadd",
    "xchg",
    "xor",
}
LEA_INSTRUCTIONS = {"lea"}
SIZE_ALWAYS_REQUIRED_INSTRUCTIONS = {"movsx", "movsxd", "movzx"}
BITS_32_RE = re.compile(r"^bits\s+32\b", re.MULTILINE)

DEFINE_RE = re.compile(r"\{\{(?:<|%)\s*define\b(.*?)(?:>|%)\}\}", re.DOTALL)
DEFINE_MODE_RE = re.compile(r"\bmode\s*=\s*[\"']([^\"']*)[\"']")
DEFINE_TITLE_RE = re.compile(r"\btitle\s*=\s*[\"']")
DEFINE_TERM_RE = re.compile(r"\bterm\s*=\s*[\"']([^\"']*)[\"']")
DEFINE_POSITIONAL_RE = re.compile(r"^\s*[\"']([^\"']*)[\"']")
BANNED_HEADING_RE = re.compile(
    r"^#{1,6}[ \t]+Итог[ \t]+и[ \t]+крючок[ \t]*$", re.IGNORECASE | re.MULTILINE
)
BANNED_HOOK_RE = re.compile(r"\*\*Крючок\.\*\*", re.IGNORECASE)
BANNED_LAB_RE = re.compile(r"\bв\s+лаборатори", re.IGNORECASE)

C_FORBIDDEN_EXEMPT_SUFFIX = "_bad.c"
C_FORBIDDEN_EXEMPT_PREFIXES = ("ub_", "ext_")


class Reporter:
    """Collects violations and prints them in one pass."""

    def __init__(self, root: Path) -> None:
        self.root = root
        self.errors: list[tuple[str, int, str]] = []

    def error(self, path: Path | str, line: int, message: str) -> None:
        if isinstance(path, Path):
            try:
                display = str(path.relative_to(self.root))
            except ValueError:
                display = str(path)
        else:
            display = path
        self.errors.append((display, line, message))

    def report(self, quiet: bool) -> int:
        for path, line, message in sorted(self.errors):
            print(f"{path}:{line}: {message}")
        if self.errors:
            print(f"\nFAIL: {len(self.errors)} style violation(s)", file=sys.stderr)
            return 1
        if not quiet:
            print("OK: style checks passed", file=sys.stderr)
        return 0


def is_exempt_c(path: Path) -> bool:
    name = path.name
    return name.endswith(C_FORBIDDEN_EXEMPT_SUFFIX) or name.startswith(
        C_FORBIDDEN_EXEMPT_PREFIXES
    )


def iter_source_files(root: Path):
    for path in sorted(root.rglob("*")):
        if not path.is_file():
            continue
        relative_parts = path.relative_to(root).parts
        if any(part in EXCLUDED_DIRS for part in relative_parts):
            continue
        suffix = path.suffix
        if suffix in ASM_SUFFIXES | C_SUFFIXES | MARKDOWN_SUFFIXES:
            yield path


def read_text(path: Path, reporter: Reporter) -> str | None:
    data = path.read_bytes()
    if b"\r" in data:
        reporter.error(path, 1, "CRLF/CR line endings are forbidden; use LF only")
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError as exc:
        reporter.error(path, 1, f"file is not valid UTF-8: {exc}")
        return None


def split_operands(operand_text: str) -> list[str]:
    parts: list[str] = []
    current: list[str] = []
    depth = 0
    for char in operand_text:
        if char == "[":
            depth += 1
        elif char == "]" and depth > 0:
            depth -= 1
        if char == "," and depth == 0:
            parts.append("".join(current))
            current = []
        else:
            current.append(char)
    parts.append("".join(current))
    return [part.strip() for part in parts if part.strip()]


def check_memory_sizes(path: Path, line_number: int, code: str, reporter: Reporter) -> None:
    tokens = code.split(None, 1)
    if not tokens:
        return
    mnemonic = tokens[0].lower()
    rest = tokens[1] if len(tokens) > 1 else ""
    if mnemonic == "lock":
        tokens = rest.split(None, 1)
        if not tokens:
            return
        mnemonic = tokens[0].lower()
        rest = tokens[1] if len(tokens) > 1 else ""
    if mnemonic in LEA_INSTRUCTIONS:
        return
    if mnemonic not in MEMORY_INSTRUCTIONS and not mnemonic.startswith("cmov"):
        return
    operands = split_operands(rest)
    has_memory = any("[" in operand for operand in operands)
    if not has_memory:
        return
    if mnemonic in SIZE_ALWAYS_REQUIRED_INSTRUCTIONS:
        if not SIZE_RE.search(code):
            reporter.error(
                path,
                line_number,
                "explicit memory operand size is required for "
                f"{mnemonic} (byte/word/dword/qword)",
            )
        return
    if SIZE_RE.search(code):
        return
    has_register = any(
        "[" not in operand and REGISTER_RE.match(operand) for operand in operands
    )
    if not has_register:
        reporter.error(
            path,
            line_number,
            "explicit memory operand size is required "
            "(byte/word/dword/qword) when no register implies it",
        )


def check_asm(path: Path, text: str, reporter: Reporter) -> None:
    lines = text.splitlines()
    has_gnu_stack_marker = any(GNU_STACK_MARKER in line for line in lines[:8])
    is_32_bit = BITS_32_RE.search(text) is not None
    if not DEFAULT_REL_RE.search(text) and not is_32_bit:
        reporter.error(path, 1, 'missing mandatory "default rel" directive')
    if not GNU_STACK_RE.search(text) and not has_gnu_stack_marker:
        reporter.error(
            path,
            1,
            "missing 'section .note.GNU-stack noalloc noexec nowrite progbits'",
        )

    section = ""
    for index, line in enumerate(lines, start=1):
        if "\t" in line:
            reporter.error(path, index, "tab character is forbidden; use 4 spaces")
        if len(line) > MAX_LINE_LENGTH:
            reporter.error(
                path, index, f"line is {len(line)} characters long (limit {MAX_LINE_LENGTH})"
            )

        stripped = line.strip()
        if not stripped or stripped.startswith(";"):
            continue

        section_match = SECTION_RE.match(line)
        if section_match:
            if line != line.lstrip():
                reporter.error(path, index, "section directive must start in column 0")
            section = section_match.group(1)
            continue

        if stripped.startswith("default ") or stripped.startswith("%"):
            if line != line.lstrip():
                reporter.error(
                    path, index, "directive must start in column 0"
                )
            continue

        if GLOBAL_RE.match(stripped):
            if not line.startswith("    ") or line.startswith("     "):
                reporter.error(
                    path,
                    index,
                    "global/extern inside .text must be indented by exactly 4 spaces",
                )
            continue

        if section in {".data", ".rodata", ".bss"}:
            if not line.startswith("    ") or line.startswith("     "):
                reporter.error(
                    path,
                    index,
                    "data declarations must be indented by exactly 4 spaces",
                )
            continue

        if section == ".text":
            if LABEL_RE.match(line):
                continue
            if not line.startswith("    "):
                reporter.error(
                    path,
                    index,
                    "instruction must be indented by 4 spaces; labels stay in column 0",
                )
                continue
            if line.startswith("     "):
                reporter.error(
                    path, index, "instruction must use exactly 4 spaces of indentation"
                )
                continue
            code = line.split(";", 1)[0]
            check_memory_sizes(path, index, code.strip(), reporter)


def check_c_sources(path: Path, text: str, reporter: Reporter) -> None:
    lines = text.splitlines()
    if not lines:
        reporter.error(path, 1, "empty source file")
        return
    if "\t" in text:
        for index, line in enumerate(lines, start=1):
            if "\t" in line:
                reporter.error(path, index, "tab character is forbidden; use 4 spaces")
    for index, line in enumerate(lines, start=1):
        if len(line) > MAX_LINE_LENGTH:
            reporter.error(
                path, index, f"line is {len(line)} characters long (limit {MAX_LINE_LENGTH})"
            )
    first_line = lines[0].lstrip("\ufeff").strip()
    if not first_line.startswith("/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */"):
        reporter.error(path, 1, "first line must be '/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */'")

    if path.suffix == ".h":
        if "#ifndef" not in text or "#define" not in text or "#endif" not in text:
            reporter.error(path, 1, "header must use classic include guards")


def run_command(command: list[str]) -> tuple[int, str]:
    try:
        completed = subprocess.run(
            command,
            check=False,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
    except OSError as exc:
        return 127, str(exc)
    return completed.returncode, completed.stdout.strip()


def check_clang_format(
    files: list[Path], reporter: Reporter, tool_missing_is_error: bool
) -> None:
    if not files:
        return
    clang_format = shutil.which("clang-format")
    if clang_format is None:
        if tool_missing_is_error:
            reporter.error("toolchain", 1, "clang-format is required but not found")
        return
    for path in files:
        returncode, output = run_command(
            [clang_format, "--dry-run", "--Werror", str(path)]
        )
        if returncode != 0:
            reporter.error(path, 1, f"clang-format violations:\n{output}")


def check_cppcheck(files: list[Path], reporter: Reporter) -> None:
    if not files:
        return
    cppcheck = shutil.which("cppcheck")
    if cppcheck is None:
        reporter.error("toolchain", 1, "cppcheck is required but not found")
        return
    for path in files:
        returncode, output = run_command(
            [
                cppcheck,
                "--quiet",
                "--std=c99",
                "--enable=warning,performance,portability",
                "--error-exitcode=2",
                "--suppress=missingIncludeSystem",
                "--inline-suppr",
                str(path),
            ]
        )
        if returncode != 0:
            reporter.error(path, 1, f"cppcheck findings:\n{output}")


def check_c_syntax(path: Path, reporter: Reporter) -> None:
    gcc = shutil.which("gcc")
    if gcc is None:
        reporter.error("toolchain", 1, "gcc is required but not found")
        return
    returncode, output = run_command(
        [
            gcc,
            "-std=c99",
            "-D_POSIX_C_SOURCE=200809L",
            "-Wall",
            "-Wextra",
            "-Werror",
            "-pedantic",
            "-fsyntax-only",
            str(path),
        ]
    )
    if returncode != 0:
        reporter.error(path, 1, f"strict C99 syntax check failed:\n{output}")


def check_markdown(path: Path, text: str, reporter: Reporter) -> None:
    for match in DEFINE_RE.finditer(text):
        args = match.group(1)
        line_number = text.count("\n", 0, match.start()) + 1
        mode_match = DEFINE_MODE_RE.search(args)
        if mode_match is None:
            reporter.error(
                path,
                line_number,
                'define must set mode="modal" explicitly (inline mode is forbidden)',
            )
        elif mode_match.group(1).strip().lower() != "modal":
            reporter.error(
                path,
                line_number,
                'define mode must be "modal"; inline mode is forbidden',
            )
        if not DEFINE_TITLE_RE.search(args):
            reporter.error(
                path, line_number, 'define must have a title="..." parameter'
            )

        term: str | None = None
        term_match = DEFINE_TERM_RE.search(args)
        if term_match is not None:
            term = term_match.group(1)
        else:
            positional_match = DEFINE_POSITIONAL_RE.match(args)
            if positional_match is not None:
                term = positional_match.group(1)
        if term is not None and "`" in term:
            reporter.error(
                path, line_number, "define term must not contain backticks"
            )

    for match in BANNED_HEADING_RE.finditer(text):
        line_number = text.count("\n", 0, match.start()) + 1
        reporter.error(
            path,
            line_number,
            'heading "Итог и крючок" is forbidden; use "## Итоги" and an admonition',
        )

    for match in BANNED_HOOK_RE.finditer(text):
        line_number = text.count("\n", 0, match.start()) + 1
        reporter.error(
            path,
            line_number,
            'bold "**Крючок.**" is forbidden; use the "Мостик к следующей лекции" admonition',
        )

    for match in BANNED_LAB_RE.finditer(text):
        line_number = text.count("\n", 0, match.start()) + 1
        reporter.error(
            path,
            line_number,
            'banned wording "в лаборатории"; use "в практикуме" or "на стенде"',
        )


def collect_files(root: Path):
    asm_files: list[Path] = []
    c_files: list[Path] = []
    md_files: list[Path] = []
    for path in iter_source_files(root):
        suffix = path.suffix
        if suffix in ASM_SUFFIXES:
            asm_files.append(path)
        elif suffix in C_SUFFIXES:
            c_files.append(path)
        elif suffix in MARKDOWN_SUFFIXES:
            md_files.append(path)
    return asm_files, c_files, md_files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parents[1],
        help="repository root (default: parent of the tests/ directory)",
    )
    parser.add_argument(
        "--no-clang-format",
        action="store_true",
        help="skip clang-format checks (used by 'make lint')",
    )
    parser.add_argument(
        "--no-cppcheck",
        action="store_true",
        help="skip cppcheck checks (used by 'make format-check')",
    )
    parser.add_argument(
        "--quiet", action="store_true", help="do not print the success message"
    )
    arguments = parser.parse_args()

    root = arguments.root.resolve()
    if not root.is_dir():
        print(f"error: root directory does not exist: {root}", file=sys.stderr)
        return 2

    reporter = Reporter(root)
    asm_files, c_files, md_files = collect_files(root)

    for path in asm_files:
        text = read_text(path, reporter)
        if text is not None:
            check_asm(path, text, reporter)

    c_to_format: list[Path] = []
    c_to_check: list[Path] = []
    c_to_analyze: list[Path] = []
    for path in c_files:
        text = read_text(path, reporter)
        if text is None:
            continue
        check_c_sources(path, text, reporter)
        if is_exempt_c(path):
            continue
        c_to_format.append(path)
        c_to_check.append(path)
        c_to_analyze.append(path)

    for path in md_files:
        text = read_text(path, reporter)
        if text is not None:
            check_markdown(path, text, reporter)

    if not arguments.no_clang_format:
        check_clang_format(c_to_format, reporter, tool_missing_is_error=True)
    if not arguments.no_cppcheck:
        check_cppcheck(c_to_analyze, reporter)
    for path in c_to_check:
        check_c_syntax(path, reporter)

    if not arguments.quiet:
        print(
            f"Scanned {len(asm_files)} asm, {len(c_files)} C, "
            f"{len(md_files)} markdown file(s).",
            file=sys.stderr,
        )
    return reporter.report(arguments.quiet)


if __name__ == "__main__":
    sys.exit(main())
