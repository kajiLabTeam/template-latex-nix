#!/bin/bash
# 変更があれば commit し、push する。
# Usage: auto-commit.sh [--no-push]

NO_PUSH=false
[ "$1" = "--no-push" ] && NO_PUSH=true

cd "$(dirname "$0")/.." || exit 1

# cron は PATH が最小限なので Nix / Homebrew を補う
export PATH="$PATH:/run/current-system/sw/bin:$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/usr/local/bin"

# 変更なし（未追跡ファイル含む）なら何もしない
[ -z "$(git status --porcelain)" ] && exit 0

git add -A
FILES=$(git diff --cached --name-only | tr '\n' ',' | sed 's/,$//; s/,/, /g')
[ -z "$FILES" ] && exit 0

git commit -q -m "Auto-commit [$(date '+%Y-%m-%d %H:%M:%S')] - Changed: $FILES" || exit 0

if [ "$NO_PUSH" = false ] && git config --get remote.origin.url >/dev/null 2>&1; then
  git push
fi
exit 0
