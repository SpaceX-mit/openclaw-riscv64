# OpenClaw Gateway 运行指南

## 问题说明

在完成 `openclaw onboard` 配置向导后，可能会遇到以下错误：

```
Health check failed: gateway closed (1006 abnormal closure (no close frame))
Gateway target: ws://127.0.0.1:18789
```

**原因**：网关（Gateway）需要在后台持续运行，但 onboard 向导不会自动启动网关进程。

## 解决方案

### 方案 1：使用提供的脚本（推荐）

项目已包含三个便捷脚本：

#### 启动网关
```bash
./start-gateway.sh
```
- 自动停止旧进程
- 后台启动网关
- 日志输出到 `~/.openclaw/logs/gateway.log`
- 显示启动状态

#### 停止网关
```bash
./stop-gateway.sh
```
- 优雅停止网关进程
- 自动清理残留进程

#### 查看状态
```bash
./gateway-status.sh
```
- 检查进程状态
- 检查端口监听
- 运行健康检查
- 显示最近日志

### 方案 2：手动启动（临时）

```bash
# 前台运行（当前终端）
./openclaw.mjs gateway run --bind loopback --port 18789

# 或后台运行
nohup ./openclaw.mjs gateway run --bind loopback --port 18789 \
  > ~/.openclaw/logs/gateway.log 2>&1 &
```

### 方案 3：systemd 服务（推荐用于生产环境）

#### 安装服务

```bash
# 1. 创建日志目录
mkdir -p ~/.openclaw/logs

# 2. 编辑服务文件，替换路径中的用户名
sed -i "s|/home/bianbu|$HOME|g" openclaw-gateway.service

# 3. 安装服务（用户级）
mkdir -p ~/.config/systemd/user
cp openclaw-gateway.service ~/.config/systemd/user/

# 4. 重载 systemd 配置
systemctl --user daemon-reload

# 5. 启动服务
systemctl --user start openclaw-gateway.service

# 6. 设置开机自启
systemctl --user enable openclaw-gateway.service

# 7. 启用用户级 systemd（必须，否则登出后服务会停止）
sudo loginctl enable-linger $USER
```

#### 管理服务

```bash
# 查看状态
systemctl --user status openclaw-gateway.service

# 查看日志
journalctl --user -u openclaw-gateway.service -f

# 重启服务
systemctl --user restart openclaw-gateway.service

# 停止服务
systemctl --user stop openclaw-gateway.service

# 禁用开机自启
systemctl --user disable openclaw-gateway.service
```

### 方案 4：tmux/screen 会话

```bash
# 使用 tmux
tmux new -s openclaw-gateway
./openclaw.mjs gateway run --bind loopback --port 18789
# 按 Ctrl+B 然后按 D 退出会话

# 重新连接
tmux attach -t openclaw-gateway

# 或使用 screen
screen -S openclaw-gateway
./openclaw.mjs gateway run --bind loopback --port 18789
# 按 Ctrl+A 然后按 D 退出会话

# 重新连接
screen -r openclaw-gateway
```

## 验证网关运行

```bash
# 1. 检查进程
ps aux | grep "openclaw.*gateway"

# 2. 检查端口
ss -ltn | grep 18789

# 3. 健康检查
./openclaw.mjs health

# 4. 查看频道状态
./openclaw.mjs channels status
```

## 网关配置说明

配置文件位置：`~/.openclaw/openclaw.json`

关键配置项：
```json
{
  "gateway": {
    "port": 18789,        // WebSocket 端口
    "mode": "local",      // 运行模式
    "bind": "loopback",   // 绑定到 127.0.0.1（本地访问）
    "auth": {
      "mode": "token",    // 认证方式
      "token": "..."      // 访问令牌
    }
  }
}
```

## 日志查看

```bash
# 查看实时日志（如果使用启动脚本）
tail -f ~/.openclaw/logs/gateway.log

# 查看最近 50 行
tail -50 ~/.openclaw/logs/gateway.log

# 搜索错误
grep -i error ~/.openclaw/logs/gateway.log
```

## 常见问题

### Q1: 端口冲突
**错误**: `Error: listen EADDRINUSE :::18789`

**解决**:
```bash
# 查找占用端口的进程
lsof -i :18789

# 或使用
ss -ltnp | grep 18789

# 停止旧进程
./stop-gateway.sh
```

### Q2: 权限问题
**错误**: `EACCES: permission denied`

**解决**:
```bash
# 检查日志目录权限
ls -ld ~/.openclaw/logs

# 创建并设置权限
mkdir -p ~/.openclaw/logs
chmod 755 ~/.openclaw/logs
```

### Q3: 网关启动后立即退出

**诊断**:
```bash
# 查看日志
tail -50 ~/.openclaw/logs/gateway.log

# 或前台运行查看详细错误
./openclaw.mjs gateway run --bind loopback --port 18789
```

### Q4: 配置文件损坏

**解决**:
```bash
# 备份当前配置
cp ~/.openclaw/openclaw.json ~/.openclaw/openclaw.json.backup

# 重新运行向导
./openclaw.mjs onboard

# 或手动编辑
vim ~/.openclaw/openclaw.json
```

## 插件加载警告

网关启动时可能出现以下警告（可忽略）：
```
[plugins] device-pair failed to load
[plugins] memory-core failed to load
```

这些是可选插件的加载失败，不影响核心功能。如需使用这些插件，需要完整构建项目。

## 下一步

网关运行后，可以：

1. **测试 AI 对话**
```bash
./openclaw.mjs agent --message "你好"
```

2. **配置消息频道**
```bash
./openclaw.mjs channels --help
```

3. **查看完整文档**
```bash
./openclaw.mjs docs
# 或访问 https://docs.openclaw.ai/
```

## 自动启动推荐配置

**推荐使用 systemd 服务**（方案 3），优点：
- ✅ 开机自启
- ✅ 自动重启（崩溃恢复）
- ✅ 统一的日志管理
- ✅ 标准的服务管理接口

---

**相关文档**:
- 构建运行指南: `BUILD_RUN_GUIDE.md`
- RISC-V 移植说明: `docs/riscv64-porting-notes.md`
- 官方文档: https://docs.openclaw.ai/
