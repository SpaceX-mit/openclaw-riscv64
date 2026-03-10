#!/usr/bin/env bash
# OpenClaw Gateway 停止脚本

echo "Stopping OpenClaw Gateway..."

# 查找并停止所有网关进程
PIDS=$(pgrep -f "openclaw.*gateway" || true)

if [ -z "$PIDS" ]; then
  echo "No gateway process found."
  exit 0
fi

echo "Found gateway process(es): $PIDS"
pkill -TERM -f "openclaw.*gateway"

# 等待进程优雅退出
sleep 2

# 检查是否还有残留进程
REMAINING=$(pgrep -f "openclaw.*gateway" || true)
if [ -n "$REMAINING" ]; then
  echo "Force killing remaining processes..."
  pkill -9 -f "openclaw.*gateway"
fi

echo "✓ Gateway stopped"
