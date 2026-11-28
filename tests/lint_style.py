# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

"""Проверки стиля и линтинга для репозитория asm-course.

Скрипт реализует машиночитаемые правила из CODE_STYLEGUIDE.md:

* лицензирование: первая строка каждого файла ``.c``, ``.h``, ``.asm``,
  ``.S`` и ``.py`` — это
  ``SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0``,
  а вторая строка строго пустая; никакой SPDX-заголовок не может
  использовать другой идентификатор;
* NASM: без табуляций и CRLF, 100 столбцов, обязательный ``default rel``,
  отступ в четыре пробела для данных и инструкций, метки в столбце 0,
  без пустой строки сразу после метки ``.text`` (пустая строка должна
  стоять перед меткой), явный размер операнда памяти там, где его нельзя
  вывести (для намеренной демонстрации неоднозначного размера проверку
  можно отключить через ``; lint:allow-ambiguous-size``), пометка GNU-stack
  и заголовочный комментарий ``; syscall: name(args)`` вокруг каждого
  блока ``syscall`` (русское пояснение — после ``—`` или ``;``);
* C99: без табуляций и CRLF, 100 столбцов, clang-format, строгая проверка
  синтаксиса с ``-std=c99 -Wall -Wextra -Werror -pedantic`` и наличие
  include guards;
* Markdown: правила шорткода ``define``, правило пустой строки после SPDX
  в фрагментах кода, запрещённые формулировки из STYLEGUIDE.md, эвристика
  плотности абзаца, отвергающая «стены текста» из перечислений inline-кода,
  запрет «сырых» блоков display-математики ``$$`` (формулы должны
  использовать шорткоды темы ``equation``/``where``) и строгая раскладка
  «Типичные сбои» (жирные метки ``Факт``/``Причина``/``Лечение`` на
  отдельных строках с принудительным переносом, без ``&nbsp;``).

Файлы, намеренно демонстрирующие неопределённое поведение (``*_bad.c``,
``ub_*.c``), и файлы с расширениями компилятора (``ext_*.c``) освобождены
от строгих проверок сборки и флагов C99, как требует руководство по стилю.

Использование:
    python3 tests/lint_style.py [--root PATH] [--no-clang-format]
                                [--no-cppcheck] [--quiet]
    python3 tests/lint_style.py --state [--site-root PATH]

Режим ``--state`` печатает по одной компактной строке на урок из
``SITE_REPO/content/assembly``: ``slug | date | weight | defines | bridge``.
Проверки линтера при этом не выполняются, поэтому новая сессия может
восстановить состояние курса, не перечитывая все статьи.

Код возврата — 1, если нарушено хотя бы одно правило.
"""

from __future__ import annotations

import argparse
import os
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
GAS_SUFFIXES = {".S"}
PYTHON_SUFFIXES = {".py"}
MARKDOWN_SUFFIXES = {".md"}
LICENSED_SUFFIXES = ASM_SUFFIXES | C_SUFFIXES | GAS_SUFFIXES | PYTHON_SUFFIXES
CODE_LICENSE = "PolyForm-Noncommercial-1.0.0"
SPDX_LINE_RE = re.compile(r"SPDX-License-Identifier:\s*(\S+)")
C_SPDX = f"/* SPDX-License-Identifier: {CODE_LICENSE} */"
NASM_SPDX = f"; SPDX-License-Identifier: {CODE_LICENSE}"
PYTHON_SPDX = f"# SPDX-License-Identifier: {CODE_LICENSE}"
MAX_LINE_LENGTH = 100
MAX_LINE_LENGTH_SUFFIXES = ASM_SUFFIXES | C_SUFFIXES

LABEL_RE = re.compile(r"^[A-Za-z_.$?@~][A-Za-z0-9_.$?@~]*:")
TEXT_LABEL_RE = re.compile(r"^[A-Za-z_.][A-Za-z0-9_.]*:\s*(?:;.*)?$")
SECTION_RE = re.compile(r"^section\s+([^\s]+)")
GLOBAL_RE = re.compile(r"^(global|extern)\b")
DEFAULT_REL_RE = re.compile(r"^default\s+rel\b", re.MULTILINE)
GNU_STACK_RE = re.compile(
    r"^section\s+\.note\.GNU-stack\s+noalloc\s+noexec\s+nowrite\s+progbits\b",
    re.MULTILINE,
)
GNU_STACK_MARKER = "; lint:allow-missing-gnu-stack"
AMBIGUOUS_SIZE_MARKER = "; lint:allow-ambiguous-size"
SYSCALL_INSN_RE = re.compile(r"^(?:syscall|int\s+0x80)$", re.IGNORECASE)
SYSCALL_HEADER_RE = re.compile(
    r"^    ;\s*syscall:\s*[A-Za-z_][A-Za-z0-9_]*\(.*\)"
    r"(?:\s*(?:—|;)\s*\S.*)?\s*$"
)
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

# Параметры шорткода Hugo заключаются в двойные кавычки или обратные
# кавычки (сырые строки); одинарные кавычки разделителями не являются.
# Значение может содержать ``>`` внутри параметра в кавычках, поэтому
# открывающий тег нельзя искать наивным нежадным шаблоном ``.*?>``.
DEFINE_OPEN_PATTERN = (
    r"\{\{(?:<|%)\s*define\b"
    r"((?:[^>\"'`]|\"[^\"]*\"|'[^']*'|`[^`]*`)*)"
    r"(?:>|%)\}\}"
)
DEFINE_RE = re.compile(DEFINE_OPEN_PATTERN)
DEFINE_PARAM_RE = re.compile(
    r"\b(?P<name>[A-Za-z_][\w-]*)\s*=\s*"
    r"(?P<value>\"[^\"]*\"|'[^']*'|`[^`]*`)"
)
DEFINE_POSITIONAL_RE = re.compile(r"^\s*(\"[^\"]*\"|'[^']*'|`[^`]*`)")
FENCED_CODE_RE = re.compile(
    r"(?ms)^[ \t]*(`{3,}|~{3,})[^\n]*\n.*?^[ \t]*\1[ \t]*$"
)
CODE_SHORTCODE_BLOCK_RE = re.compile(
    r"(?s)\{\{[<%]\s*code\b.*?[>%]\}\}.*?\{\{[<%]\s*/\s*code\s*[>%]\}\}"
)
SENTENCE_END_RE = re.compile(r"(?:[.!?…][»\"'”’)\]]*)\s+$")
SENTENCE_END_AT_END_RE = re.compile(r"(?:[.!?…][»\"'”’)\]]*)$")
LIST_MARKER_ONLY_RE = re.compile(r"^(?:[-*+]|\d+[.)])$")
BANNED_HEADING_RE = re.compile(
    r"^#{1,6}[ \t]+Итог[ \t]+и[ \t]+крючок[ \t]*$", re.IGNORECASE | re.MULTILINE
)
BANNED_HOOK_RE = re.compile(r"\*\*Крючок\.\*\*", re.IGNORECASE)
BANNED_LAB_RE = re.compile(r"\bлаборатор", re.IGNORECASE)
FAILURE_HEADING_RE = re.compile(r"^##[ \t]+Типичные[ \t]+сбои[ \t]*$")
FAILURE_SECTION_END_RE = re.compile(r"^#{1,2}[ \t]+\S")
FAILURE_ITEM_RE = re.compile(r"^[ \t]{0,3}\d+[.)][ \t]+")
FAILURE_BOLD_LABEL_RE = re.compile(
    r"\*\*(Факт(?:\s+из\s+GDB)?|Причина|Лечение):\*\*"
)
FAILURE_LABEL_RE = re.compile(r"(Факт(?:\s+из\s+GDB)?|Причина|Лечение):")
NBSP_RE = re.compile(r"&nbsp;|&#160;|&#xa0;", re.IGNORECASE)

# Голос повествования: автор говорит от первого лица единственного числа
# («я»), к читателю обращаются на «вы» или в повелительном наклонении.
# Формы первого лица множественного числа запрещены: они размывают, кто
# именно провёл опыт.
FIRST_PERSON_PLURAL_WORDS = (
    r"мы|нас|нам|нами|"
    r"наш(?:а|е|и|его|ей|ему|им|их|ими|ем|ую)?|"
    r"давайте|"
    r"собираем|собер[её]м|собрали|разбираем|разбер[её]м|разбер[её]мся|разобрали|"
    r"смотрим|посмотрим|рассмотрим|рассмотрели|видим|увидим|увидели|"
    r"знаем|узнаем|понимаем|пойм[её]м|поняли|"
    r"бер[её]м|возьм[её]м|взяли|"
    r"делаем|сделаем|сделали|проверяем|проверим|проверили|"
    r"запускаем|запустим|получаем|получим|получили|"
    r"измеряем|измерим|измеряли|"
    r"пишем|напишем|писали|читаем|прочитаем|читали|"
    r"строим|построим|строили|"
    r"ид[её]м|пойд[её]м|перейд[её]м|проходим|пройд[её]м|прошли|"
    r"говорим|скажем|объясняем|объясним|объяснили|"
    r"сравниваем|сравним|сравнили|выясняем|выясним|выяснили|"
    r"убеждаемся|убедимся|убедились|познакомились|встретились|"
    r"останавливаемся|остановимся|остановились|спускаемся|спустимся|спустились|"
    r"добавляем|добавим|добавили|меняем|изменим|изменили|"
    r"показываем|покажем|показали|называем|назвали|"
    r"используем|использовали|применяем|применили|"
    r"ожидаем|ожидали|помним|имеем|хотели|могли|сумели|смогли|будем|"
    r"сталкиваемся|возвращаемся|вернулись|обращаемся|обратились|"
    r"касаемся|косн[её]мся|коснулись|встречаем|"
    r"работаем|работали|считаем|посчитали|держим|"
    r"открываем|откроем|сверили|сохранили|научились"
)
BANNED_FIRST_PERSON_PLURAL_RE = re.compile(
    rf"(?<![\w-])(?:{FIRST_PERSON_PLURAL_WORDS})(?![\w-])", re.IGNORECASE
)
FENCE_RE = re.compile(r"^\s*(```|~~~)")
CODE_SHORTCODE_OPEN_RE = re.compile(r"\{\{<\s*code\b")
CODE_SHORTCODE_CLOSE_RE = re.compile(r"\{\{<\s*/\s*code\s*>\}\}")
INLINE_CODE_RE = re.compile(r"`[^`\n]*`")
DASH_ENUM_RE = re.compile(r"\s—\s")
LIST_ITEM_RE = re.compile(r"^\s{0,3}(?:[-*+]|\d+[.)])\s+")
HEADING_RE = re.compile(r"^\s{0,3}#{1,6}\s")
TABLE_ROW_RE = re.compile(r"^\s*\|")
SHORTCODE_LINE_RE = re.compile(r"^\s*\{\{[<%].*?[>%]\}\}\s*$")
DEFINE_BLOCK_RE = re.compile(
    DEFINE_OPEN_PATTERN + r".*?\{\{(?:<|%)\s*/\s*define\s*(?:>|%)\}\}",
    re.DOTALL,
)
SHORTCODE_TAG_RE = re.compile(r"\{\{[<%].*?[>%]\}\}", re.DOTALL)
RAW_DISPLAY_MATH_RE = re.compile(r"\$\$")

# Пороги плотности абзацев. Абзац, накопивший несколько фрагментов
# inline-кода (или несколько определений вида «X — ...»), — это перечисление,
# которому место в маркированном списке или компактной таблице, а не в прозе.
DENSE_DASHES = 3
DENSE_CODE_WITH_DASHES = 5
DENSE_DASH_PAIR = 2
DENSE_CODE_TOKENS = 10
DENSE_CODE_LENGTH = 300
DENSE_CODE_WITH_LENGTH = 5
DENSE_LENGTH = 450
DENSE_WALL_LENGTH = 700

STATE_LESSON_RE = re.compile(r"^\d{2}-.+\.md$")
STATE_FRONTMATTER_RE = re.compile(r"^---\s*\r?\n(.*?)\r?\n---\s*(?:\r?\n|$)", re.DOTALL)
STATE_BRIDGE_RE = re.compile(
    r"\{\{<\s*admonition\b[^>]*\btitle\s*=\s*[\"'][^\"']*"
    r"Мостик\s+к\s+следующей\s+лекции[^\"']*[\"'][^>]*>\}\}"
    r"(.*?)\{\{<\s*/\s*admonition\s*>\}\}",
    re.DOTALL,
)
STATE_BRIDGE_MAX = 160

C_FORBIDDEN_EXEMPT_SUFFIX = "_bad.c"
C_FORBIDDEN_EXEMPT_PREFIXES = ("ub_", "ext_")


class Reporter:
    """Собирает нарушения и выводит их за один проход."""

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
        if suffix in LICENSED_SUFFIXES | MARKDOWN_SUFFIXES:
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


def expected_spdx_line(path: Path) -> str | None:
    suffix = path.suffix
    if suffix in ASM_SUFFIXES:
        return NASM_SPDX
    if suffix in C_SUFFIXES | GAS_SUFFIXES:
        return C_SPDX
    if suffix in PYTHON_SUFFIXES:
        return PYTHON_SPDX
    return None


def check_license_header(path: Path, text: str, reporter: Reporter) -> None:
    expected = expected_spdx_line(path)
    if expected is None:
        return
    lines = text.splitlines()
    if not lines:
        reporter.error(path, 1, "empty source file")
        return
    if lines[0] != expected:
        reporter.error(path, 1, f'first line must be "{expected}"')
    if len(lines) < 2 or lines[1] != "":
        reporter.error(
            path,
            2,
            "second line must be empty: exactly one blank line must follow the SPDX header",
        )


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


def check_syscall_blocks(path: Path, lines: list[str], reporter: Reporter) -> None:
    """Требует наличия заголовочного комментария в стиле C и пустых строк вокруг syscall."""
    for index, line in enumerate(lines):
        code = line.split(";", 1)[0].strip()
        if not SYSCALL_INSN_RE.match(code):
            continue

        block_start = index
        cursor = index - 1
        while cursor >= 0:
            previous = lines[cursor]
            previous_code = previous.split(";", 1)[0].strip()
            if (
                not previous_code
                or previous.strip().startswith(";")
                or LABEL_RE.match(previous)
                or not previous.startswith("    ")
            ):
                break
            block_start = cursor
            cursor -= 1

        header = lines[block_start - 1] if block_start > 0 else ""
        if not SYSCALL_HEADER_RE.match(header):
            reporter.error(
                path,
                index + 1,
                'syscall block needs a header comment '
                '"    ; syscall: name(arg1, ...)" indented by 4 spaces',
            )

        if block_start >= 2:
            before = lines[block_start - 2]
            before_code = before.split(";", 1)[0].strip()
            if before_code and not LABEL_RE.match(before):
                reporter.error(
                    path,
                    block_start,
                    "syscall block must be preceded by a blank line",
                )

        if index + 1 < len(lines) and lines[index + 1].strip():
            reporter.error(
                path,
                index + 1,
                "syscall block must be followed by a blank line",
            )


def check_asm(path: Path, text: str, reporter: Reporter) -> None:
    check_license_header(path, text, reporter)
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
                if TEXT_LABEL_RE.match(line) and index < len(lines):
                    if not lines[index].strip():
                        reporter.error(
                            path,
                            index,
                            "blank line after a .text label is forbidden; "
                            "put the blank line before the label and start "
                            "with an instruction or comment",
                        )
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
            if AMBIGUOUS_SIZE_MARKER in line:
                continue
            code = line.split(";", 1)[0]
            check_memory_sizes(path, index, code.strip(), reporter)

    check_syscall_blocks(path, lines, reporter)


def check_c_sources(path: Path, text: str, reporter: Reporter) -> None:
    check_license_header(path, text, reporter)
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

    if path.suffix == ".h":
        if "#ifndef" not in text or "#define" not in text or "#endif" not in text:
            reporter.error(path, 1, "header must use classic include guards")


def check_plain_source(path: Path, text: str, reporter: Reporter) -> None:
    check_license_header(path, text, reporter)
    for index, line in enumerate(text.splitlines(), start=1):
        if "\t" in line:
            reporter.error(path, index, "tab character is forbidden; use 4 spaces")
        if len(line) > MAX_LINE_LENGTH:
            reporter.error(
                path, index, f"line is {len(line)} characters long (limit {MAX_LINE_LENGTH})"
            )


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
                # Новые версии cppcheck сообщают об усечённом анализе ветвлений
                # как об информационном сообщении; это не дефект кода.
                "--suppress=normalCheckLevelMaxBranches",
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


def iter_prose_lines(text: str):
    """Выдаёт номер строки и саму строку вне огороженных блоков и шорткодов кода.

    Фрагменты кода, стенограммы терминала и встроенный код — это цитаты:
    правила повествования внутри них не действуют.
    """
    in_fence = False
    in_code_shortcode = False
    for number, line in enumerate(text.splitlines(), start=1):
        if FENCE_RE.match(line):
            in_fence = not in_fence
            yield number, ""
            continue
        if in_fence:
            continue
        opens = CODE_SHORTCODE_OPEN_RE.search(line) is not None
        closes = CODE_SHORTCODE_CLOSE_RE.search(line) is not None
        if opens:
            in_code_shortcode = not closes
            yield number, ""
            continue
        if closes:
            in_code_shortcode = False
            yield number, ""
            continue
        if in_code_shortcode:
            continue
        yield number, INLINE_CODE_RE.sub("", line)


def collect_prose_paragraphs(text: str) -> list[tuple[int, str]]:
    """Возвращает начальную строку и абзац только для повествовательного текста.

    Блок front matter, заголовки, огороженные блоки, шорткоды ``{{< code >}}``,
    таблицы, элементы списков, отдельные строки шорткодов/HTML и продолжения
    блоков пропускаются: правило плотности относится к обычным абзацам.
    """
    lines = text.lstrip("\ufeff").splitlines()
    index = 0
    if lines and lines[0].strip() == "---":
        index = 1
        while index < len(lines) and lines[index].strip() != "---":
            index += 1
        index += 1

    paragraphs: list[tuple[int, str]] = []
    current: list[str] = []
    start = 0
    in_fence = False
    in_code_shortcode = False
    in_list = False
    in_table = False

    def flush() -> None:
        nonlocal current
        if current:
            paragraphs.append((start, " ".join(current)))
            current = []

    for number in range(index + 1, len(lines) + 1):
        line = lines[number - 1]
        stripped = line.strip()
        if FENCE_RE.match(line):
            flush()
            in_fence = not in_fence
            in_list = False
            in_table = False
            continue
        if in_fence:
            continue
        if CODE_SHORTCODE_OPEN_RE.search(line) is not None:
            flush()
            in_code_shortcode = True
            in_list = False
            in_table = False
            continue
        if CODE_SHORTCODE_CLOSE_RE.search(line) is not None:
            flush()
            in_code_shortcode = False
            continue
        if in_code_shortcode:
            continue
        if not stripped:
            flush()
            in_list = False
            in_table = False
            continue
        if HEADING_RE.match(line):
            flush()
            in_list = False
            in_table = False
            continue
        if TABLE_ROW_RE.match(line):
            flush()
            in_table = True
            continue
        if in_table:
            in_table = False
        if SHORTCODE_LINE_RE.match(line) or stripped.startswith("<!--"):
            flush()
            continue
        if stripped.startswith("<") and stripped.endswith(">"):
            flush()
            continue
        if LIST_ITEM_RE.match(line):
            flush()
            in_list = True
            continue
        if in_list:
            if line[:1].isspace():
                continue
            in_list = False
        if not current:
            start = number
        current.append(stripped)

    flush()
    return paragraphs


def prose_paragraph_metrics(paragraph: str) -> tuple[int, int, int]:
    """Возвращает для абзаца число токенов inline-кода, число определений с тире и длину.

    Тексты глоссариев внутри шорткодов ``define`` сначала удаляются: это
    словарные подсказки, а не связное повествование.
    """
    text = DEFINE_BLOCK_RE.sub(" ", paragraph)
    text = SHORTCODE_TAG_RE.sub(" ", text)
    code_tokens = len(INLINE_CODE_RE.findall(text))
    dash_count = len(DASH_ENUM_RE.findall(text))
    return code_tokens, dash_count, len(text)


def check_markdown_paragraph_density(
    path: Path, text: str, reporter: Reporter
) -> None:
    """Отвергает абзацы прозы, которые на деле являются плотными перечислениями."""
    for start, paragraph in collect_prose_paragraphs(text):
        code_tokens, dash_count, length = prose_paragraph_metrics(paragraph)
        reason = ""
        if dash_count >= DENSE_DASHES:
            reason = f"{dash_count} definitions of the form 'X — ...'"
        elif (
            code_tokens >= DENSE_CODE_WITH_DASHES
            and dash_count >= DENSE_DASH_PAIR
        ):
            reason = (
                f"{code_tokens} inline-code fragments and "
                f"{dash_count} definitions of the form 'X — ...'"
            )
        elif code_tokens >= DENSE_CODE_TOKENS and length >= DENSE_CODE_LENGTH:
            reason = f"{code_tokens} inline-code fragments in {length} characters"
        elif (
            code_tokens >= DENSE_CODE_WITH_LENGTH and length >= DENSE_LENGTH
        ):
            reason = f"{code_tokens} inline-code fragments in {length} characters"
        elif length >= DENSE_WALL_LENGTH:
            reason = f"a wall of text {length} characters long"
        if not reason:
            continue
        reporter.error(
            path,
            start,
            "prose paragraph is a dense enumeration "
            f"({reason}); use a bullet list or a compact table",
        )


def check_markdown_failure_sections(
    path: Path, text: str, reporter: Reporter
) -> None:
    """Проверяет строгий формат раздела «Типичные сбои».

    Каждый элемент должен быть пунктом нумерованного списка, где метки
    ``**Факт...:**``, ``**Причина:**`` и ``**Лечение:**`` выделены жирным
    и стоят в начале отдельной строки. Соседние строки внутри элемента
    соединяются обратной косой чертой в конце строки (жёсткий перенос
    CommonMark); огороженный блок кода может заменить перенос, но только
    если отделён пустыми строками и после закрывающего ограждения нет
    обратной косой черты.
    """
    lines = text.splitlines()
    bounds = None
    for index, line in enumerate(lines):
        if FAILURE_HEADING_RE.match(line):
            end = len(lines)
            for cursor in range(index + 1, len(lines)):
                if FAILURE_SECTION_END_RE.match(lines[cursor]):
                    end = cursor
                    break
            bounds = (index, end)
            break
    if bounds is None:
        return

    heading, end = bounds
    section_start = heading + 1

    fence_lines: set[int] = set()
    code_lines: set[int] = set()
    in_fence = False
    for index in range(section_start, end):
        line = lines[index]
        if FENCE_RE.match(line):
            fence_lines.add(index)
            in_fence = not in_fence
            continue
        if in_fence:
            code_lines.add(index)

    for index in range(section_start, end):
        if NBSP_RE.search(lines[index]):
            reporter.error(
                path,
                index + 1,
                'residual "&nbsp;" in "Типичные сбои"; '
                'use a trailing backslash "\\" for a hard line break',
            )

    in_fence = False
    for index in sorted(fence_lines):
        line = lines[index]
        if not in_fence:
            if line.rstrip().endswith("\\"):
                reporter.error(
                    path,
                    index + 1,
                    'do not put a hard-line-break backslash on a code fence',
                )
            if index > section_start and lines[index - 1].strip() != "":
                reporter.error(
                    path,
                    index + 1,
                    "a blank line must precede a fenced block in "
                    '"Типичные сбои"',
                )
            in_fence = True
        else:
            if line.rstrip().endswith("\\"):
                reporter.error(
                    path,
                    index + 1,
                    'do not put a hard-line-break backslash after a closing fence',
                )
            if index + 1 < end and lines[index + 1].strip() != "":
                reporter.error(
                    path,
                    index + 1,
                    "a blank line must follow a fenced block in "
                    '"Типичные сбои"',
                )
            in_fence = False

    items = [
        index
        for index in range(section_start, end)
        if index not in code_lines
        and index not in fence_lines
        and FAILURE_ITEM_RE.match(lines[index])
    ]
    if not items:
        reporter.error(
            path,
            heading + 1,
            'section "Типичные сбои" must contain a numbered list of failures',
        )
        return

    for position, item_start in enumerate(items):
        item_end = items[position + 1] if position + 1 < len(items) else end
        seen: set[str] = set()
        for index in range(item_start, item_end):
            if index in code_lines or index in fence_lines:
                continue
            line = INLINE_CODE_RE.sub("", lines[index])
            for match in FAILURE_BOLD_LABEL_RE.finditer(line):
                label = match.group(1)
                key = "Факт" if label.startswith("Факт") else label
                seen.add(key)
                if line[: match.start()].strip():
                    reporter.error(
                        path,
                        index + 1,
                        f'label "**{label}:**" must start its own line; '
                        "do not glue it to the previous sentence",
                    )
                if index == item_start:
                    continue
                previous = lines[index - 1]
                if key == "Факт":
                    if not previous.rstrip().endswith("\\"):
                        reporter.error(
                            path,
                            index + 1,
                            f'missing hard line break before "**{label}:**"; '
                            'end the previous line with "\\"',
                        )
                    continue
                if not previous.strip():
                    cursor = index - 2
                    while cursor >= item_start and not lines[cursor].strip():
                        cursor -= 1
                    if cursor < item_start or cursor not in fence_lines:
                        reporter.error(
                            path,
                            index + 1,
                            f'missing hard line break before "**{label}:**"; '
                            'end the previous content line with "\\"',
                        )
                elif index - 1 in fence_lines:
                    reporter.error(
                        path,
                        index + 1,
                        f'a blank line must separate the code fence from '
                        f'"**{label}:**"; do not put "\\" after the fence',
                    )
                elif not previous.rstrip().endswith("\\"):
                    reporter.error(
                        path,
                        index + 1,
                        f'missing hard line break before "**{label}:**"; '
                        'end the previous line with "\\"',
                    )

            without_bold = FAILURE_BOLD_LABEL_RE.sub("", line)
            for match in FAILURE_LABEL_RE.finditer(without_bold):
                reporter.error(
                    path,
                    index + 1,
                    f'label "{match.group(1)}:" must be bold: '
                    f"**{match.group(1)}:**",
                )

        for label in ("Факт", "Причина", "Лечение"):
            if label not in seen:
                reporter.error(
                    path,
                    item_start + 1,
                    f'failure item is missing "**{label}:**"',
                )


def check_markdown_spdx(path: Path, text: str, reporter: Reporter) -> None:
    """Проверяет строки SPDX внутри огороженных блоков и шорткодов ``{{< code >}}``."""
    lines = text.splitlines()
    in_fence = False
    in_code = False
    for index, line in enumerate(lines, start=1):
        if FENCE_RE.match(line):
            in_fence = not in_fence
            continue
        if CODE_SHORTCODE_OPEN_RE.search(line) is not None:
            in_code = True
            continue
        if CODE_SHORTCODE_CLOSE_RE.search(line) is not None:
            in_code = False
            continue
        if not (in_fence or in_code):
            continue
        if "SPDX-License-Identifier" not in line:
            continue
        match = SPDX_LINE_RE.search(line)
        if match is None:
            reporter.error(path, index, "malformed SPDX-License-Identifier line")
            continue
        identifier = match.group(1)
        if identifier != CODE_LICENSE:
            reporter.error(
                path,
                index,
                f'SPDX identifier must be "{CODE_LICENSE}", got "{identifier}"',
            )
        if index >= len(lines) or lines[index] != "":
            reporter.error(
                path,
                index + 1,
                "line after SPDX in a code block must be empty",
            )


def check_markdown_raw_display_math(
    path: Path, text: str, reporter: Reporter
) -> None:
    """Запрещает «сырые» блоки display-математики ``$$...$$`` вне шорткода ``equation``.

    Тема biforma выводит display-формулы через шорткод ``{{< equation >}}``,
    который добавляет нумерацию и якоря. Сырой блок ``$$`` обходит этот
    слой, поэтому одна и та же формула остаётся без номера и без ссылки ``eqref``.
    Огороженный код и фрагменты ``{{< code >}}`` — цитаты, они пропускаются.
    """
    in_fence = False
    in_code_shortcode = False
    for index, line in enumerate(text.splitlines(), start=1):
        if FENCE_RE.match(line):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        if CODE_SHORTCODE_OPEN_RE.search(line) is not None:
            in_code_shortcode = CODE_SHORTCODE_CLOSE_RE.search(line) is None
            continue
        if CODE_SHORTCODE_CLOSE_RE.search(line) is not None:
            in_code_shortcode = False
            continue
        if in_code_shortcode:
            continue
        without_inline_code = INLINE_CODE_RE.sub("", line)
        if RAW_DISPLAY_MATH_RE.search(without_inline_code) is None:
            continue
        reporter.error(
            path,
            index,
            'raw "$$" display math is forbidden; wrap the formula in '
            "{{< equation >}} and put the variables in {{< where >}}",
        )


def define_param(args: str, name: str) -> str | None:
    """Возвращает значение параметра шорткода без окружающих кавычек."""
    for match in DEFINE_PARAM_RE.finditer(args):
        if match.group("name") == name:
            value = match.group("value")
            return value[1:-1]
    return None


def visible_text(fragment: str) -> str:
    """Приблизительно вычисляет видимый текст встроенного фрагмента Markdown/HTML.

    Обратные кавычки inline-кода удаляются вместе с HTML-тегами, поскольку
    и то и другое — форматирование. Первый оставшийся символ — то, что
    читатель видит в начале термина.
    """
    fragment = re.sub(r"`([^`]*)`", r"\1", fragment)
    fragment = re.sub(r"<[^>]+>", "", fragment)
    return fragment.strip()


def define_opens_sentence(text: str, start: int) -> bool:
    """Определяет, открывает ли блок define в позиции ``start`` предложение или абзац."""
    line_start = text.rfind("\n", 0, start) + 1
    prefix = text[line_start:start]
    stripped = re.sub(r"^(?:>\s*)+", "", prefix).strip()
    if stripped:
        if LIST_MARKER_ONLY_RE.fullmatch(stripped):
            return True
        return SENTENCE_END_RE.search(prefix) is not None
    before = text[:line_start].rstrip("\n")
    if not before:
        return True
    previous = before.rsplit("\n", 1)[-1].strip()
    if not previous:
        return True
    if (
        HEADING_RE.match(previous)
        or TABLE_ROW_RE.match(previous)
        or previous.startswith("```")
        or previous.startswith("~~~")
        or SHORTCODE_LINE_RE.match(previous)
    ):
        return True
    return SENTENCE_END_AT_END_RE.search(previous) is not None


def define_is_standalone(text: str, start: int, end: int) -> bool:
    """Определяет, занимает ли блок define собственную строку или абзац."""
    line_start = text.rfind("\n", 0, start) + 1
    line_end = text.find("\n", end)
    if line_end < 0:
        line_end = len(text)
    before = text[line_start:start].strip()
    after = text[end:line_end].strip()
    before = re.sub(r"^(?:>\s*)*(?:[-*+]|\d+[.)])$", "", before).strip()
    return not before and not after


def markdown_code_ranges(text: str) -> list[tuple[int, int]]:
    """Возвращает диапазоны, занятые огороженными блоками и шорткодами ``code``."""
    ranges = [
        (match.start(), match.end()) for match in FENCED_CODE_RE.finditer(text)
    ]
    ranges.extend(
        (match.start(), match.end())
        for match in CODE_SHORTCODE_BLOCK_RE.finditer(text)
    )
    return ranges


def in_code_range(position: int, ranges: list[tuple[int, int]]) -> bool:
    return any(start <= position < end for start, end in ranges)


def check_markdown(path: Path, text: str, reporter: Reporter) -> None:
    check_markdown_spdx(path, text, reporter)
    check_markdown_raw_display_math(path, text, reporter)
    check_markdown_paragraph_density(path, text, reporter)
    check_markdown_failure_sections(path, text, reporter)
    code_ranges = markdown_code_ranges(text)
    for match in DEFINE_RE.finditer(text):
        if in_code_range(match.start(), code_ranges):
            continue
        args = match.group(1)
        line_number = text.count("\n", 0, match.start()) + 1
        mode = define_param(args, "mode")
        if mode is None:
            reporter.error(
                path,
                line_number,
                'define must set mode="modal" explicitly (inline mode is forbidden)',
            )
        elif mode.strip().lower() != "modal":
            reporter.error(
                path,
                line_number,
                'define mode must be "modal"; inline mode is forbidden',
            )

        title = define_param(args, "title")
        if title is None:
            reporter.error(
                path, line_number, 'define must have a title="..." parameter'
            )
        else:
            title = title.strip()
            if not title:
                reporter.error(path, line_number, "define title must not be empty")
            else:
                title_visible = visible_text(title)
                if title_visible[:1].isalpha() and title_visible[:1].islower():
                    reporter.error(
                        path,
                        line_number,
                        'define title must start with a capital letter',
                    )
                if "(" not in title or ")" not in title:
                    reporter.error(
                        path,
                        line_number,
                        'define title must use the form "Term (short explanation)"',
                    )

        term = define_param(args, "term")
        if term is None:
            positional_match = DEFINE_POSITIONAL_RE.match(args)
            if positional_match is not None:
                term = positional_match.group(1)[1:-1]
        if term is not None:
            clean_term = term.strip()
            if not clean_term:
                reporter.error(path, line_number, "define term must not be empty")
            else:
                visible_term = visible_text(clean_term)
                if (
                    visible_term[:1].isalpha()
                    and visible_term[:1].islower()
                    and define_opens_sentence(text, match.start())
                ):
                    reporter.error(
                        path,
                        line_number,
                        "define term opens a sentence with a lowercase letter; "
                        "prefix it with a capitalised word "
                        '(e.g. "Инструкции {{< define ... >}}")',
                    )
                if title:
                    first_word = visible_term.split()[0]
                    is_acronym = len(first_word) > 1 and first_word.isupper()
                    dictionary_form = re.split(
                        r"\s*\(", title, maxsplit=1
                    )[0].strip()
                    if (
                        visible_term[:1].isupper()
                        and not is_acronym
                        and visible_term.lower() == dictionary_form.lower()
                    ):
                        reporter.error(
                            path,
                            line_number,
                            "define term repeats the dictionary form from title; "
                            "use the case required by the sentence",
                        )

    for match in DEFINE_BLOCK_RE.finditer(text):
        if in_code_range(match.start(), code_ranges):
            continue
        if define_is_standalone(text, match.start(), match.end()):
            reporter.error(
                path,
                text.count("\n", 0, match.start()) + 1,
                "define must be embedded in a sentence: a block alone on its "
                "line/paragraph is forbidden",
            )

    for number, line in iter_prose_lines(text):
        if not line:
            continue
        seen: set[str] = set()
        for match in BANNED_FIRST_PERSON_PLURAL_RE.finditer(line):
            word = match.group(0)
            if word.lower() in seen:
                continue
            seen.add(word.lower())
            reporter.error(
                path,
                number,
                f'banned first-person plural "{word}"; '
                'use first person singular ("я"), "вы" or an impersonal phrase',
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
            'banned wording with the root "лаборатор"; use "в практикуме" or "на стенде"',
        )


def collect_files(root: Path):
    asm_files: list[Path] = []
    c_files: list[Path] = []
    plain_files: list[Path] = []
    md_files: list[Path] = []
    for path in iter_source_files(root):
        suffix = path.suffix
        if suffix in ASM_SUFFIXES:
            asm_files.append(path)
        elif suffix in C_SUFFIXES:
            c_files.append(path)
        elif suffix in GAS_SUFFIXES | PYTHON_SUFFIXES:
            plain_files.append(path)
        elif suffix in MARKDOWN_SUFFIXES:
            md_files.append(path)
    return asm_files, c_files, plain_files, md_files


def parse_frontmatter(text: str) -> dict[str, str]:
    """Возвращает простые скалярные поля front matter (без зависимости от PyYAML)."""
    match = STATE_FRONTMATTER_RE.match(text.lstrip("\ufeff"))
    if match is None:
        return {}
    fields: dict[str, str] = {}
    for line in match.group(1).splitlines():
        if not line or line[0].isspace() or line.lstrip().startswith("#"):
            continue
        key, separator, value = line.partition(":")
        if not separator:
            continue
        fields[key.strip()] = value.strip().strip("\"'")
    return fields


def define_terms(text: str) -> str:
    """Возвращает уникальные термины define в порядке документа."""
    terms: list[str] = []
    seen: set[str] = set()
    for match in DEFINE_RE.finditer(text):
        args = match.group(1)
        term = define_param(args, "term")
        if term is None:
            positional_match = DEFINE_POSITIONAL_RE.match(args)
            term = (
                positional_match.group(1)[1:-1]
                if positional_match is not None
                else ""
            )
        term = term.strip()
        if term and term not in seen:
            seen.add(term)
            terms.append(term)
    return ", ".join(terms) if terms else "—"


def last_bridge_line(text: str) -> str:
    """Возвращает последнюю непустую строку внутри admonition-мостика курса."""
    match = STATE_BRIDGE_RE.search(text)
    if match is None:
        return "—"
    for line in reversed(match.group(1).splitlines()):
        compact = re.sub(r"\s+", " ", line).strip()
        if compact:
            if len(compact) > STATE_BRIDGE_MAX:
                compact = compact[: STATE_BRIDGE_MAX - 1].rstrip() + "…"
            return compact
    return "—"


def resolve_assembly_dir(root: Path, explicit: Path | None) -> Path | None:
    """Находит SITE_REPO/content/assembly для режима --state."""

    def usable(path: Path) -> bool:
        return path.is_dir() and any(path.glob("*.md"))

    if explicit is not None:
        base = explicit.expanduser()
        for candidate in (base / "content" / "assembly", base / "assembly", base):
            if usable(candidate):
                return candidate
        return None

    candidates: list[Path] = []
    site_env = os.environ.get("SITE_REPO")
    if site_env:
        base = Path(site_env).expanduser()
        candidates.extend([base / "content" / "assembly", base])
    logical_pwd = Path(os.environ.get("PWD", os.getcwd()))
    candidates.extend(
        [
            logical_pwd / "site" / "content" / "assembly",
            logical_pwd.parent / "site" / "content" / "assembly",
            root.parent / "site" / "content" / "assembly",
            root.parent.parent / "site" / "content" / "assembly",
        ]
    )
    for candidate in candidates:
        if usable(candidate):
            return candidate
    return None


def print_state(root: Path, site_root: Path | None) -> int:
    assembly_dir = resolve_assembly_dir(root, site_root)
    if assembly_dir is None:
        print(
            "error: cannot find SITE_REPO/content/assembly; "
            "pass --site-root /path/to/site or set SITE_REPO",
            file=sys.stderr,
        )
        return 2

    rows: list[tuple[int, str, str]] = []
    for path in sorted(assembly_dir.glob("*.md")):
        if not STATE_LESSON_RE.match(path.name):
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as exc:
            print(f"error: cannot read {path}: {exc}", file=sys.stderr)
            return 2
        fields = parse_frontmatter(text)
        slug = fields.get("slug") or path.stem
        date = fields.get("date") or "—"
        weight = fields.get("weight") or "—"
        try:
            order = int(weight)
        except ValueError:
            order = 999
        line = (
            f"{slug} | {date} | {weight} | "
            f"{define_terms(text)} | {last_bridge_line(text)}"
        )
        rows.append((order, path.name, line))

    if not rows:
        print(f"error: no lesson markdown in {assembly_dir}", file=sys.stderr)
        return 2
    for _, _, line in sorted(rows):
        print(line)
    return 0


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
    parser.add_argument(
        "--state",
        action="store_true",
        help="print one summary line per lesson from SITE_REPO/content/assembly",
    )
    parser.add_argument(
        "--site-root",
        type=Path,
        help="Hugo site root for --state (default: $SITE_REPO or ../site)",
    )
    arguments = parser.parse_args()

    root = arguments.root.resolve()
    if not root.is_dir():
        print(f"error: root directory does not exist: {root}", file=sys.stderr)
        return 2

    if arguments.state:
        return print_state(root, arguments.site_root)

    reporter = Reporter(root)
    asm_files, c_files, plain_files, md_files = collect_files(root)

    # Статьи курса находятся в SITE_REPO; они тоже проверяются, когда соседняя
    # копия сайта доступна (в автономной CI-копии проверка молча пропускается).
    site_assembly = resolve_assembly_dir(root, None)
    if site_assembly is not None:
        known = {path.resolve() for path in md_files}
        for path in sorted(site_assembly.glob("*.md")):
            if path.resolve() not in known:
                md_files.append(path)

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

    for path in plain_files:
        text = read_text(path, reporter)
        if text is not None:
            check_plain_source(path, text, reporter)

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
            f"{len(plain_files)} plain source, {len(md_files)} markdown file(s).",
            file=sys.stderr,
        )
    return reporter.report(arguments.quiet)


if __name__ == "__main__":
    sys.exit(main())
