#!/usr/bin/env bash
# OpenClaw Gateway 启动脚本

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$HOME/.openclaw/logs"
LOG_FILE="$LOG_DIR/gateway.log"

# 创建日志目录
mkdir -p "$LOG_DIR"

echo "Starting OpenClaw Gateway..."
echo "Log file: $LOG_FILE"

# 停止已存在的网关进程
pkill -9 -f "openclaw.*gateway" || true

# 启动网关（后台运行，输出到日志文件）
cd "$SCRIPT_DIR"
nohup ./openclaw.mjs gateway run --bind loopback --port 18789 \
  > "$LOG_FILE" 2>&1 &

GATEWAY_PID=$!
echo "Gateway started with PID: $GATEWAY_PID"

# 等待网关启动
sleep 3

# 检查进程是否还在运行
if ps -p $GATEWAY_PID > /dev/null; then
  echo "✓ Gateway is running"
  echo "  PID: $GATEWAY_PID"
  echo "  Port: 18789"
  echo "  Log: $LOG_FILE"

  # 显示最后几行日志
  echo ""
  echo "Recent log output:"
  tail -10 "$LOG_FILE"
else
  echo "✗ Gateway failed to start. Check log file:"
  tail -20 "$LOG_FILE"
  exit 1
fi
