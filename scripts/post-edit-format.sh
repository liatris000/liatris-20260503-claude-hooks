#!/usr/bin/env bash
# Claude Code PostToolUse(Write/Edit) hook
# ファイル編集後に自動フォーマット・lintを実行する

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")

[ -z "$FILE_PATH" ] && exit 0
[ ! -f "$FILE_PATH" ] && exit 0

LOG_FILE="${HOME}/.claude/hooks/format-audit.log"
mkdir -p "$(dirname "$LOG_FILE")"
TIMESTAMP=$(date '+%Y-%m-%dT%H:%M:%S')

EXT="${FILE_PATH##*.}"

format_python() {
  if command -v black &>/dev/null; then
    black --quiet "$FILE_PATH" && echo "${TIMESTAMP} [black] ${FILE_PATH}" >> "$LOG_FILE"
  elif command -v autopep8 &>/dev/null; then
    autopep8 --in-place "$FILE_PATH" && echo "${TIMESTAMP} [autopep8] ${FILE_PATH}" >> "$LOG_FILE"
  fi

  if command -v ruff &>/dev/null; then
    ruff check --fix --quiet "$FILE_PATH" 2>/dev/null || true
  fi
}

format_js_ts() {
  if command -v prettier &>/dev/null; then
    prettier --write --log-level warn "$FILE_PATH" && echo "${TIMESTAMP} [prettier] ${FILE_PATH}" >> "$LOG_FILE"
  fi
}

format_go() {
  if command -v gofmt &>/dev/null; then
    gofmt -w "$FILE_PATH" && echo "${TIMESTAMP} [gofmt] ${FILE_PATH}" >> "$LOG_FILE"
  fi
}

format_shell() {
  if command -v shfmt &>/dev/null; then
    shfmt -w "$FILE_PATH" && echo "${TIMESTAMP} [shfmt] ${FILE_PATH}" >> "$LOG_FILE"
  fi
}

case "$EXT" in
  py)       format_python ;;
  js|jsx)   format_js_ts ;;
  ts|tsx)   format_js_ts ;;
  go)       format_go ;;
  sh|bash)  format_shell ;;
  *)        exit 0 ;;
esac

exit 0
