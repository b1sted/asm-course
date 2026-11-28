#!/usr/bin/env bash
# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0

# Полная локальная проверка, повторяющая конвейер CI.
set -euo pipefail

cd "$(dirname "$0")/.."

make format-check
make build
make test
make leaks
make lint
