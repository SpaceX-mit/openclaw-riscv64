#!/usr/bin/env bash
# OpenClaw Gateway 状态检查脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$HOME/.openclaw/logs/gateway.log"

echo "=== OpenClaw Gateway Status ==="
echo ""

# 检查进程
PIDS=$(pgrep -f "openclaw.*gateway" || true)
if [ -n "$PIDS" ]; then
  echo "✓ Process Status: Running"
  echo "  PIDs: $PIDS"

  # 显示进程详情
  ps aux | grep -E "$PIDS" | grep -v grep
else
  echo "✗ Process Status: Not Running"
fi

echo ""

# 检查端口
if ss -ltn | grep -q ":18789"; then
  echo "✓ Port 18789: Listening"
  ss -ltnp | grep 18789
else
  echo "✗ Port 18789: Not Listening"
fi

echo ""

# 检查健康状态
echo "=== Health Check ==="
cd "$SCRIPT_DIR"
./openclaw.mjs health 2>&1 || echo "✗ Health check failed"

echo ""

# 显示最近日志
if [ -f "$LOG_FILE" ]; then
  echo "=== Recent Logs (last 15 lines) ==="
  tail -15 "$LOG_FILE"
else
  echo "No log file found at: $LOG_FILE"
fi
