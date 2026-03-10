# OpenClaw 快速参考

## 网关管理（每次使用前必须启动）

```bash
# 启动网关
./start-gateway.sh

# 查看状态
./gateway-status.sh

# 停止网关
./stop-gateway.sh
```

## 基本使用

```bash
# 测试 AI 对话
./openclaw.mjs agent --message "你好，请介绍一下自己"

# 查看健康状态
./openclaw.mjs health

# 查看频道状态
./openclaw.mjs channels status

# 查看配置
./openclaw.mjs config get

# 查看帮助
./openclaw.mjs --help
```

## 配置文件位置

- **主配置**: `~/.openclaw/openclaw.json`
- **日志目录**: `~/.openclaw/logs/`
- **会话数据**: `~/.openclaw/agents/main/sessions/`

## 当前配置

- **AI 模型**: Moonshot Kimi K2.5
- **网关地址**: ws://127.0.0.1:18789
- **工作空间**: ~/.openclaw/workspace

## 常用命令

```bash
# 重新配置
./openclaw.mjs onboard

# 配置新的 AI 模型
./openclaw.mjs config

# 查看所有代理
./openclaw.mjs agents list

# 运行诊断
./openclaw.mjs doctor

# 打开控制面板
./openclaw.mjs dashboard
```

## 故障排查

1. **网关无法连接** → 运行 `./start-gateway.sh`
2. **端口冲突** → 运行 `./stop-gateway.sh` 然后重启
3. **查看错误日志** → `tail -50 ~/.openclaw/logs/gateway.log`
4. **完整诊断** → `./openclaw.mjs doctor`

## 文档

- **构建指南**: `BUILD_RUN_GUIDE.md`
- **网关运行**: `GATEWAY_RUN_GUIDE.md`
- **在线文档**: https://docs.openclaw.ai/

---

**重要**: 每次重启系统后需要手动运行 `./start-gateway.sh`，或配置 systemd 服务自动启动（参见 GATEWAY_RUN_GUIDE.md）
