# OpenClaw RISC-V 64 完整安装包

**版本**: 2026.3.9-riscv64
**平台**: Linux RISC-V 64
**打包日期**: 2026-03-10

## 📦 包含内容

- `openclaw-2026.3.9-riscv64.tgz` - OpenClaw npm 安装包 (33 MB)
- `install-riscv64.sh` - 自动化安装脚本
- `patch-rolldown-binding.mjs` - RISC-V rolldown binding 补丁
- `riscv64-porting-notes.md` - RISC-V 平台移植说明
- `README.md` - 本文件

## 🚀 快速安装

### 方式 1: 自动化安装（推荐）

```bash
chmod +x install-riscv64.sh
./install-riscv64.sh
```

安装脚本会引导您选择：
- **全局安装** (需要 sudo，安装到系统目录)
- **本地安装** (安装到当前目录的 openclaw-local/)
- **用户目录安装** (安装到 ~/.openclaw/)

### 方式 2: 手动安装

#### 2.1 全局安装

```bash
# 使用 npm
sudo npm install -g openclaw-2026.3.9-riscv64.tgz --ignore-scripts

# 或使用 pnpm
sudo pnpm add -g openclaw-2026.3.9-riscv64.tgz --ignore-scripts
```

#### 2.2 本地安装

```bash
mkdir openclaw-local && cd openclaw-local
npm init -y
npm install ../openclaw-2026.3.9-riscv64.tgz --ignore-scripts
cd ..
```

#### 2.3 应用 RISC-V 补丁

**非常重要**: 安装后必须应用 RISC-V 补丁！

```bash
# 进入安装目录
cd <安装目录>/node_modules/openclaw

# 运行补丁脚本
node /path/to/patch-rolldown-binding.mjs
```

补丁脚本会：
- 下载 RISC-V 版本的 rolldown native binding
- 安装到正确的位置
- 验证安装成功

## 📋 系统要求

- **架构**: RISC-V 64 (riscv64)
- **Node.js**: 22.0.0 或更高版本
- **内存**: 建议 4GB 以上
- **磁盘空间**: 至少 500MB

### 检查系统信息

```bash
# 检查架构
uname -m          # 应显示 riscv64

# 检查 Node.js 版本
node -v           # 应为 v22.x.x 或更高

# 检查内存
free -h

# 检查磁盘空间
df -h
```

## 🔧 RISC-V 特定说明

### 1. Rolldown Native Binding

OpenClaw 使用 rolldown 作为构建工具，需要原生 binding。官方发布版本不包含 RISC-V binding，因此需要手动安装：

```bash
node patch-rolldown-binding.mjs
```

此脚本会从 https://github.com/dengxifeng/rolldown 下载 RISC-V 版本。

### 2. Wasm Trap Handler 问题

RISC-V Sv39 虚拟地址空间有限（512GB），V8 的 Wasm trap handler 可能导致地址空间耗尽。如果遇到问题，设置：

```bash
export NODE_OPTIONS="--disable-wasm-trap-handler"
```

### 3. 跳过原生模块构建

某些依赖（如 node-llama-cpp）需要编译原生模块，但不影响核心功能。使用 `--ignore-scripts` 跳过：

```bash
npm install --ignore-scripts
pnpm install --ignore-scripts
```

## 📖 使用指南

### 1. 初始配置

```bash
openclaw onboard
```

配置向导会引导您：
- 选择 AI 提供商（支持 Moonshot、OpenAI、Anthropic 等）
- 配置 API 密钥
- 设置网关选项

### 2. 启动网关

```bash
# 前台运行
openclaw gateway run --bind loopback --port 18789

# 或使用后台服务（如果安装了 systemd）
systemctl --user start openclaw-gateway
```

### 3. 测试 AI 对话

```bash
# 单次对话
openclaw agent --message "你好，介绍一下自己"

# 交互式 TUI
openclaw tui

# 指定模型
openclaw agent --message "解释一下 RISC-V 架构" --model kimi-k2.5
```

### 4. 常用命令

```bash
# 查看状态
openclaw channels status
openclaw gateway status

# 管理配置
openclaw config get
openclaw config set gateway.port 18789

# 查看日志
openclaw logs

# 更新
npm update -g openclaw  # 全局安装
```

## 🛠️ 故障排查

### 问题 1: Command not found

**症状**: `openclaw: command not found`

**解决方案**:
- 全局安装：检查 npm global bin 是否在 PATH 中
  ```bash
  npm config get prefix
  # 应该在 PATH 中
  ```
- 用户安装：确保 ~/.local/bin 在 PATH 中
  ```bash
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
  source ~/.bashrc
  ```

### 问题 2: Rolldown binding 错误

**症状**: `Cannot find module '@rolldown/binding-linux-riscv64-gnu'`

**解决方案**:
```bash
cd $(npm root -g)/openclaw  # 全局安装
# 或 cd ./openclaw-local/node_modules/openclaw  # 本地安装

node /path/to/patch-rolldown-binding.mjs
```

### 问题 3: 内存不足

**症状**: JavaScript heap out of memory

**解决方案**:
```bash
export NODE_OPTIONS="--max-old-space-size=4096"
```

### 问题 4: TUI 启动失败

**症状**: TypeError: tui.addInputListener is not a function

**解决方案**:
此安装包已包含修复。如果仍有问题：
1. 检查 @mariozechner/pi-tui 版本是否为 0.57.1
2. 重新应用补丁：`node patch-rolldown-binding.mjs`
3. 使用 `openclaw agent` 命令作为替代

### 问题 5: 网关连接失败

**症状**: Health check failed: gateway closed (1006)

**解决方案**:
1. 确保网关正在运行：
   ```bash
   ps aux | grep "openclaw.*gateway"
   ```
2. 检查端口是否监听：
   ```bash
   ss -ltnp | grep 18789
   ```
3. 重新启动网关：
   ```bash
   openclaw gateway run --bind loopback --port 18789
   ```

## 📚 技术细节

### 已知限制

1. **原生模块**: 某些可选依赖的原生模块可能无法编译，但不影响核心功能
2. **Wasm 性能**: 部分 Wasm 优化在 RISC-V 上可能受限
3. **内存使用**: 建议至少 4GB RAM，大型会话可能需要更多

### 性能优化

```bash
# 减少内存使用
export OPENCLAW_TEST_PROFILE=low

# 禁用 Wasm trap handler
export NODE_OPTIONS="--disable-wasm-trap-handler --max-old-space-size=4096"

# 限制并发
openclaw config set agents.defaults.maxConcurrent 2
```

### 目录结构

```
~/.openclaw/
├── openclaw.json          # 配置文件
├── agents/                # Agent 数据
│   └── main/
│       ├── sessions/      # 会话历史
│       └── agent/         # Agent 状态
├── credentials/           # 凭证存储
├── logs/                  # 日志文件
│   └── gateway.log
└── extensions/            # 插件
```

## 🔗 相关资源

- **官方文档**: https://docs.openclaw.ai/
- **GitHub**: https://github.com/openclaw/openclaw
- **RISC-V 移植说明**: riscv64-porting-notes.md
- **问题反馈**: https://github.com/openclaw/openclaw/issues

## 📝 版本历史

### 2026.3.9-riscv64 (2026-03-10)

**RISC-V 特定修复**:
- ✅ 更新 pi-tui 及相关依赖到 0.57.1
- ✅ 修复 OAuth 导入路径（4个文件）
- ✅ 完整构建成功（338 文件，10.6 MB）
- ✅ TUI 功能已验证可用
- ✅ 包含 rolldown RISC-V binding 补丁

**核心功能**:
- AI 对话（支持多个提供商）
- 网关服务
- TUI 交互界面
- 会话管理
- 多 Agent 支持

## ⚖️ 许可证

OpenClaw 使用 MIT 许可证。详见源码仓库。

## 💡 提示

1. **首次使用**: 建议先运行 `openclaw onboard` 完成配置
2. **开发模式**: 如需开发，使用 `pnpm dev` 启动
3. **生产部署**: 建议使用 systemd 服务管理网关
4. **备份配置**: 定期备份 ~/.openclaw/openclaw.json

---

**支持**: 如有问题，请查阅 RISC-V 移植说明或在 GitHub 提 Issue。
