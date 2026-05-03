#!/usr/bin/env bash
# Claude Code PreToolUse(Bash) hook
# 危険なコマンドパターンを検知し、実行前にブロックする

set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_input',{}).get('command',''))" 2>/dev/null || echo "")

# 危険パターン定義
DANGER_PATTERNS=(
  "rm -rf /"
  "rm -rf ~"
  "chmod 777"
  "dd if=/dev/zero"
  "> /etc/passwd"
  "curl.*| bash"
  "wget.*| sh"
  ":(){ :|:& };:"
)

LOG_FILE="${HOME}/.claude/hooks/bash-audit.log"
mkdir -p "$(dirname "$LOG_FILE")"
TIMESTAMP=$(date '+%Y-%m-%dT%H:%M:%S')

# 監査ログに記録
echo "${TIMESTAMP} CMD: ${COMMAND}" >> "$LOG_FILE"

# 危険パターンチェック
for pattern in "${DANGER_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qF "$pattern"; then
    echo "${TIMESTAMP} BLOCKED: ${COMMAND}" >> "$LOG_FILE"
    echo "::error::🚫 危険なコマンドをブロックしました: ${pattern}"
    # exit 2 でツール実行をブロック
    exit 2
  fi
done

# 本番環境への直接操作を検知
if echo "$COMMAND" | grep -qE "(kubectl|helm).*(prod|production)"; then
  echo "${TIMESTAMP} WARNING: 本番操作検知: ${COMMAND}" >> "$LOG_FILE"
  echo "::warning::⚠️ 本番環境への操作が検知されました。意図した操作か確認してください。"
fi

exit 0
