# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# aliases.sh — сокращения для чтения бинарников.
# Подключение: source aliases.sh (в ~/.bashrc или ~/.zshrc).

alias elf='readelf -W'
alias disasm='objdump -d -M intel --no-show-raw-insn'
alias hex='xxd -g 1'
alias gdb-clean='gdb -q --nx'
