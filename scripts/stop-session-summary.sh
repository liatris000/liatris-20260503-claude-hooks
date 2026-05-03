#!/usr/bin/env bash
# Claude Code Stop hook
# セッション終了時に作業サマリを生成してファイルに保存する

set -euo pipefail

INPUT=$(cat)
SUMMARY=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
print(d.get('stop_hook_active', False))
" 2>/dev/null || echo "false")

# stop_hook_active が true の場合は無限ループ防止のためスキップ
[ "$SUMMARY" = "True" ] && exit 0

SESSIONS_DIR="${HOME}/.claude/sessions"
mkdir -p "$SESSIONS_DIR"

DATE=$(date '+%Y-%m-%d')
TIME=$(date '+%H:%M:%S')
SESSION_FILE="${SESSIONS_DIR}/${DATE}.md"

# セッション情報を収集
EDITED_FILES=$(echo "$INPUT" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    files = d.get('edited_files', [])
    if files:
        print('\n'.join(['- ' + f for f in files]))
    else:
        print('- (なし)')
except:
    print('- (取得失敗)')
" 2>/dev/null)

# サマリをMarkdownで追記
cat >> "$SESSION_FILE" << MARKDOWN

## セッション終了: ${TIME}

### 編集ファイル
${EDITED_FILES}

### git diff --stat
\`\`\`
$(git diff --stat 2>/dev/null | tail -5 || echo "(git情報なし)")
\`\`\`

---
MARKDOWN

echo "📋 セッションサマリを保存しました: ${SESSION_FILE}"
exit 0
