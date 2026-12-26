#!/bin/sh
# Git Bash would rewrite tool switches such as /nologo into paths.
MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL="*" exec python -B "$(dirname "$0")/toolkit/ws.py" "$@"
