# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# aliases.sh — shortcuts for reading binaries.
# Load with: source aliases.sh (in ~/.bashrc or ~/.zshrc).

alias elf='readelf -W'
alias disasm='objdump -d -M intel --no-show-raw-insn'
alias hex='xxd -g 1'
alias gdb-clean='gdb -q --nx'
