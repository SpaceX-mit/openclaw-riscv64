# OpenClaw 完整使用指南 - RISC-V 64 平台

## 📖 目录

1. [构建安装](#构建安装)
2. [网关管理](#网关管理)
3. [基本使用](#基本使用)
4. [常见问题](#常见问题)
5. [高级配置](#高级配置)

---

## 构建安装

### 环境要求

- **平台**: Linux RISC-V 64
- **Node.js**: >= 22.12.0
- **包管理器**: pnpm 10.23.0

### 安装步骤

```bash
# 1. 安装依赖（跳过问题脚本）
pnpm install --ignore-scripts

# 2. 应用 RISC-V 平台补丁
node scripts/patch-rolldown-binding.mjs

# 3. 创建日志目录
mkdir -p ~/.openclaw/logs

# 4. 验证安装
./openclaw.mjs --version
```

**详细说明**: 参见 `BUILD_RUN_GUIDE.md`

---

## 网关管理

### ⚠️ 重要：网关必须运行

OpenClaw 使用网关（Gateway）架构，**所有功能都依赖网关运行**。

### 快速启动

```bash
# 启动网关（推荐）
./start-gateway.sh
```

**输出示例**：
```
Starting OpenClaw Gateway...
Log file: /home/bianbu/.openclaw/logs/gateway.log
Gateway started with PID: 123456
✓ Gateway is running
  PID: 123456
  Port: 18789
  Log: /home/bianbu/.openclaw/logs/gateway.log
```

### 管理命令

```bash
# 查看状态
./gateway-status.sh

# 停止网关
./stop-gateway.sh

# 查看实时日志
tail -f ~/.openclaw/logs/gateway.log
```

### 开机自启（可选）

**配置 systemd 服务**：

```bash
# 1. 编辑服务文件，替换路径
sed -i "s|/home/bianbu|$HOME|g" openclaw-gateway.service

# 2. 安装服务
mkdir -p ~/.config/systemd/user
cp openclaw-gateway.service ~/.config/systemd/user/

# 3. 启动并启用
systemctl --user daemon-reload
systemctl --user enable --now openclaw-gateway.service

# 4. 允许用户服务在登出后继续运行
sudo loginctl enable-linger $USER
```

**详细说明**: 参见 `GATEWAY_RUN_GUIDE.md`

---

## 基本使用

### 初次配置

```bash
# 运行配置向导
./openclaw.mjs onboard
```

向导会引导你完成：
- ✅ AI 模型配置（已配置：Moonshot Kimi K2.5）
- ✅ 网关设置（本地模式，端口 18789）
- ✅ 工具配置（编程工具集）
- ✅ 代理默认设置

### AI 对话测试

```bash
# 方式 1: 指定代理名称
./openclaw.mjs agent --agent main --message "你好，请介绍一下自己"

# 方式 2: 指定会话 ID
./openclaw.mjs agent --session-id test-session --message "写一个 Python 函数计算斐波那契数列"

# 方式 3: 交互模式
./openclaw.mjs agent --agent main
```

### 常用命令

```bash
# 查看健康状态
./openclaw.mjs health

# 查看频道状态
./openclaw.mjs channels status

# 查看配置
./openclaw.mjs config get

# 查看所有代理
./openclaw.mjs agents list

# 运行诊断
./openclaw.mjs doctor

# 查看帮助
./openclaw.mjs --help
```

### 配置管理

```bash
# 获取配置值
./openclaw.mjs config get gateway.mode

# 设置配置值
./openclaw.mjs config set agents.defaults.model.primary "moonshot/kimi-k2.5"

# 打开配置文件
vim ~/.openclaw/openclaw.json
```

---

## 常见问题

### Q1: 网关连接失败

**错误**：
```
Health check failed: gateway closed (1006 abnormal closure)
```

**解决**：
```bash
# 1. 检查网关是否运行
./gateway-status.sh

# 2. 如果未运行，启动网关
./start-gateway.sh

# 3. 验证连接
./openclaw.mjs health
```

### Q2: 端口被占用

**错误**：
```
Error: listen EADDRINUSE :::18789
```

**解决**：
```bash
# 查找占用端口的进程
ss -ltnp | grep 18789

# 停止旧网关
./stop-gateway.sh

# 重新启动
./start-gateway.sh
```

### Q3: AI 调用失败

**错误**：
```
Error: API key not found
```

**解决**：
```bash
# 1. 检查配置
./openclaw.mjs config get auth.profiles

# 2. 重新配置
./openclaw.mjs configure

# 3. 或手动编辑
vim ~/.openclaw/openclaw.json
```

### Q4: 插件加载警告

**警告**：
```
[plugins] device-pair failed to load
[plugins] memory-core failed to load
```

**说明**：这些是可选插件，不影响核心功能。可以忽略。

### Q5: 会话找不到

**错误**：
```
Error: Pass --to <E.164>, --session-id, or --agent to choose a session
```

**解决**：
```bash
# 使用 --agent 参数指定代理
./openclaw.mjs agent --agent main --message "你的消息"

# 或创建新会话
./openclaw.mjs agent --session-id my-session --message "你的消息"
```

---

## 高级配置

### 配置文件位置

| 文件/目录 | 说明 |
|----------|------|
| `~/.openclaw/openclaw.json` | 主配置文件 |
| `~/.openclaw/logs/` | 日志目录 |
| `~/.openclaw/agents/main/sessions/` | 会话数据 |
| `~/.openclaw/workspace/` | 工作空间 |
| `~/.openclaw/extensions/` | 用户扩展 |

### 当前配置概览

```json
{
  "gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "loopback"
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "moonshot/kimi-k2.5"
      }
    }
  }
}
```

### 多模型配置

```bash
# 添加新模型
./openclaw.mjs configure

# 在命令中指定模型
./openclaw.mjs agent --agent main --model "openai/gpt-4" --message "你的消息"
```

### 日志管理

```bash
# 查看网关日志
tail -f ~/.openclaw/logs/gateway.log

# 查看错误日志
grep -i error ~/.openclaw/logs/gateway.log

# 清理旧日志
> ~/.openclaw/logs/gateway.log
```

### 备份和恢复

```bash
# 备份配置
./openclaw.mjs backup create

# 查看备份
./openclaw.mjs backup list

# 恢复备份
./openclaw.mjs backup restore <backup-file>
```

---

## 性能优化建议

### RISC-V 平台特定

1. **V8 Wasm 优化已自动应用**
   - `--disable-wasm-trap-handler` 标志自动注入
   - 避免虚拟地址空间耗尽

2. **原生依赖已优化**
   - rolldown RISC-V 绑定已安装
   - matrix-sdk 使用支持 RISC-V 的 fork

3. **可选依赖**
   - node-llama-cpp 需要手动编译（需要 cmake/make）
   - 不影响核心功能

---

## 开发与调试

### 开发模式运行

```bash
# 开发模式（自动重载）
pnpm dev

# 网关开发模式
pnpm gateway:dev

# 跳过频道初始化
OPENCLAW_SKIP_CHANNELS=1 pnpm gateway:dev
```

### 调试技巧

```bash
# 启用详细日志
./openclaw.mjs --log-level debug gateway run

# 前台运行网关（查看实时输出）
./openclaw.mjs gateway run --bind loopback --port 18789

# 检查配置有效性
./openclaw.mjs config validate
```

### 测试

```bash
# 运行测试
pnpm test

# 运行特定测试
pnpm test <test-file>

# 代码检查
pnpm check
```

---

## 资源链接

- **快速参考**: `QUICK_REFERENCE.md`
- **构建指南**: `BUILD_RUN_GUIDE.md`
- **网关运行**: `GATEWAY_RUN_GUIDE.md`
- **RISC-V 说明**: `docs/riscv64-porting-notes.md`
- **官方文档**: https://docs.openclaw.ai/
- **GitHub**: https://github.com/openclaw/openclaw

---

## 贡献与反馈

遇到问题？
```bash
# 运行诊断并收集信息
./openclaw.mjs doctor

# 提交 Issue
# https://github.com/openclaw/openclaw/issues
```

---

**版本信息**
- OpenClaw: 2026.2.10 (74890a5)
- 平台: linux-riscv64
- Node.js: v22.22.0
- 最后更新: 2026-03-10
