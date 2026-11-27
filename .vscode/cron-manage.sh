#!/bin/bash
# 自動 commit の cron ジョブ管理
# Usage: cron-manage.sh {start|start-no-push|stop|status}

DIR="$(cd "$(dirname "$0")" && pwd)"
LOG="$DIR/.auto-commit.log"
JOB="*/5 * * * * \"$DIR/auto-commit.sh\" >> \"$LOG\" 2>&1"
JOB_NO_PUSH="*/5 * * * * \"$DIR/auto-commit.sh\" --no-push >> \"$LOG\" 2>&1"
MARK="$DIR/auto-commit.sh"

others() { crontab -l 2>/dev/null | grep -vF "$MARK"; }

case "$1" in
  start)
    (others; echo "$JOB") | crontab -
    echo "✓ 開始しました（5分ごと、自動push有効）"; crontab -l | grep -F "$MARK" ;;
  start-no-push)
    (others; echo "$JOB_NO_PUSH") | crontab -
    echo "✓ 開始しました（5分ごと、自動push無効）"; crontab -l | grep -F "$MARK" ;;
  stop)
    others | crontab -
    echo "✓ 停止しました" ;;
  status)
    if crontab -l 2>/dev/null | grep -qF "$MARK"; then
      echo "🟢 実行中"; crontab -l | grep -F "$MARK"
    else
      echo "🔴 停止中"
    fi ;;
  *)
    echo "使用方法: $0 {start|start-no-push|stop|status}"; exit 1 ;;
esac
