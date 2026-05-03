#!/usr/bin/env bash
# Claude Code Hooks セットアップスクリプト
# 使い方: bash install.sh

set -euo pipefail

HOOKS_DIR="${HOME}/.claude/hooks"
SETTINGS_DIR="${HOME}/.claude"

echo "🔧 Claude Code Hooks セットアップを開始します..."
echo ""

# フックスクリプトをコピー
mkdir -p "$HOOKS_DIR"
cp scripts/pre-bash-guard.sh     "${HOOKS_DIR}/pre-bash-guard.sh"
cp scripts/post-edit-format.sh   "${HOOKS_DIR}/post-edit-format.sh"
cp scripts/stop-session-summary.sh "${HOOKS_DIR}/stop-session-summary.sh"

chmod +x "${HOOKS_DIR}"/*.sh
echo "✅ フックスクリプトをインストールしました: ${HOOKS_DIR}"

# settings.json をマージ（既存設定がある場合は確認）
if [ -f "${SETTINGS_DIR}/settings.json" ]; then
  echo ""
  echo "⚠️  既存の settings.json が見つかりました。"
  echo "   手動で examples/settings.json の hooks セクションをマージしてください:"
  echo "   ${SETTINGS_DIR}/settings.json"
else
  cp examples/settings.json "${SETTINGS_DIR}/settings.json"
  echo "✅ settings.json をインストールしました"
fi

echo ""
echo "🎉 セットアップ完了！"
echo ""
echo "📁 インストール先:"
echo "   ${HOOKS_DIR}/pre-bash-guard.sh      (危険コマンドブロック)"
echo "   ${HOOKS_DIR}/post-edit-format.sh    (自動フォーマット)"
echo "   ${HOOKS_DIR}/stop-session-summary.sh (セッションサマリ)"
echo ""
echo "📋 セッションログ確認:"
echo "   cat ~/.claude/hooks/bash-audit.log"
echo "   cat ~/.claude/sessions/\$(date +%Y-%m-%d).md"
