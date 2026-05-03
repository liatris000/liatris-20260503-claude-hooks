# Claude Code Hooks 自動化スクリプト集

Claude Code の Hooks 機能を使って開発ワークフローを自動化するスクリプト集です。

## デモ

👉 [ライブデモ (GitHub Pages)](https://liatris000.github.io/liatris-20260503-claude-hooks/)

## 含まれるフック

| スクリプト | イベント | 役割 |
|---|---|---|
| `pre-bash-guard.sh` | PreToolUse (Bash) | 危険コマンドをブロックし監査ログに記録 |
| `post-edit-format.sh` | PostToolUse (Write/Edit) | 拡張子に応じた自動フォーマット実行 |
| `stop-session-summary.sh` | Stop | セッション終了時の作業サマリ生成 |

## セットアップ

```bash
git clone https://github.com/liatris000/liatris-20260503-claude-hooks.git
cd liatris-20260503-claude-hooks
bash scripts/install.sh
```

## 動作確認

```bash
# 危険コマンドブロックのテスト
echo '{"tool_input": {"command": "rm -rf /"}}' | bash scripts/pre-bash-guard.sh
# → exit 2 でブロック

# 通常コマンドの通過確認
echo '{"tool_input": {"command": "ls -la"}}' | bash scripts/pre-bash-guard.sh
# → exit 0 で通過
```

## settings.json への組み込み方

`~/.claude/settings.json` に `examples/settings.json` の `hooks` セクションをコピーしてください。

## 参考

- [Claude Code Hooks ドキュメント](https://code.claude.com/docs/ja/hooks-guide)
- [Zenn 記事](https://zenn.dev/liatris)
