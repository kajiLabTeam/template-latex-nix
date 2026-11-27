#!/usr/bin/env bash
# プロジェクト単位のセットアップ（direnv 許可・textlint・VS Code 拡張）
# 前提: Nix と direnv（シェルへの hook 済み）はインストール済み
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PATH:/opt/homebrew/bin:/nix/var/nix/profiles/default/bin"

for c in nix direnv; do
  command -v "$c" >/dev/null || { echo "$c が見つかりません．README の手順 1〜3 を先に実行してください．"; exit 1; }
done

echo "==> direnv allow"
direnv allow

echo "==> textlint のインストール"
direnv exec . textlint-setup

if command -v code >/dev/null; then
  echo "==> VS Code 拡張のインストール"
  for ext in mkhl.direnv james-yu.latex-workshop 3w36zj6.textlint; do
    code --install-extension "$ext"
  done
else
  echo "code コマンドが無いため，VS Code 拡張は .vscode/extensions.json の推奨から入れてください．"
fi

echo "完了．VS Code では Developer: Reload Window を実行してください．"
