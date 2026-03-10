# OpenClaw RISC-V 平台文档导航

欢迎使用 OpenClaw！本目录包含了在 RISC-V 64 位平台上运行 OpenClaw 的完整指南。

## 🚀 快速开始

**首次使用？按此顺序阅读：**

1. **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** ⚡
   - 快速参考卡片
   - 最常用命令
   - 故障排查快查

2. **启动网关（必需）**
   ```bash
   ./start-gateway.sh
   ```

3. **测试运行**
   ```bash
   ./openclaw.mjs agent --agent main --message "你好"
   ```

## 📚 完整文档

### 新手必读

- **[COMPLETE_GUIDE.md](COMPLETE_GUIDE.md)** 📖
  - **推荐首选**：完整使用指南
  - 涵盖安装、配置、使用、故障排查
  - 适合：所有用户

### 专题文档

- **[BUILD_RUN_GUIDE.md](BUILD_RUN_GUIDE.md)** 🔧
  - 构建和运行指南
  - RISC-V 平台特定说明
  - 依赖安装和补丁应用
  - 适合：需要了解构建细节的用户

- **[GATEWAY_RUN_GUIDE.md](GATEWAY_RUN_GUIDE.md)** 🌐
  - 网关运行详细说明
  - 4 种运行方案（脚本、systemd、tmux、手动）
  - 持久化运行配置
  - 适合：需要配置网关自启的用户

- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** ⚡
  - 快速命令参考
  - 常用操作清单
  - 适合：日常使用查询

### 上游文档

- **[docs/riscv64-porting-notes.md](docs/riscv64-porting-notes.md)** 🏗️
  - RISC-V 移植技术说明
  - 适合：开发者和贡献者

## 🛠️ 管理脚本

| 脚本 | 功能 | 使用频率 |
|------|------|---------|
| `start-gateway.sh` | 启动网关 | ⭐⭐⭐ 每次使用前 |
| `gateway-status.sh` | 查看状态 | ⭐⭐ 故障排查时 |
| `stop-gateway.sh` | 停止网关 | ⭐ 不使用时 |

### 脚本使用示例

```bash
# 启动
./start-gateway.sh

# 检查状态
./gateway-status.sh

# 停止
./stop-gateway.sh
```

## 🎯 常见任务索引

### 安装和配置

| 任务 | 文档位置 |
|------|---------|
| 首次安装 | BUILD_RUN_GUIDE.md → 快速开始 |
| RISC-V 补丁 | BUILD_RUN_GUIDE.md → 验证安装 |
| 初始配置 | COMPLETE_GUIDE.md → 初次配置 |
| 配置 AI 模型 | COMPLETE_GUIDE.md → 多模型配置 |

### 运行和管理

| 任务 | 文档位置 |
|------|---------|
| 启动网关 | GATEWAY_RUN_GUIDE.md → 方案 1 |
| 开机自启 | GATEWAY_RUN_GUIDE.md → 方案 3 (systemd) |
| 查看日志 | COMPLETE_GUIDE.md → 日志管理 |
| 健康检查 | QUICK_REFERENCE.md → 常用命令 |

### 故障排查

| 问题 | 文档位置 |
|------|---------|
| 网关连接失败 | COMPLETE_GUIDE.md → Q1 |
| 端口被占用 | COMPLETE_GUIDE.md → Q2 |
| AI 调用失败 | COMPLETE_GUIDE.md → Q3 |
| 插件加载警告 | COMPLETE_GUIDE.md → Q4 |

## 📋 文件清单

### 文档文件

```
COMPLETE_GUIDE.md       - 完整使用指南（推荐）
BUILD_RUN_GUIDE.md      - 构建运行指南
GATEWAY_RUN_GUIDE.md    - 网关运行指南
QUICK_REFERENCE.md      - 快速参考卡片
README_DOCS.md          - 本文件
```

### 脚本文件

```
start-gateway.sh        - 启动网关（后台运行）
stop-gateway.sh         - 停止网关
gateway-status.sh       - 查看网关状态
openclaw-gateway.service - systemd 服务配置
```

### 配置文件

```
~/.openclaw/openclaw.json              - 主配置文件
~/.openclaw/logs/gateway.log           - 网关日志
~/.config/systemd/user/openclaw-gateway.service - systemd 服务
```

## 🔍 快速查找

### 我想...

- **启动 OpenClaw** → `./start-gateway.sh`
- **测试 AI 对话** → `./openclaw.mjs agent --agent main --message "你好"`
- **查看状态** → `./gateway-status.sh`
- **配置开机自启** → GATEWAY_RUN_GUIDE.md 方案 3
- **查看日志** → `tail -f ~/.openclaw/logs/gateway.log`
- **解决问题** → COMPLETE_GUIDE.md 常见问题
- **查看配置** → `cat ~/.openclaw/openclaw.json`

### 错误信息快速查找

| 错误关键词 | 查看文档 |
|-----------|---------|
| `gateway closed` | COMPLETE_GUIDE.md → Q1 |
| `EADDRINUSE` | COMPLETE_GUIDE.md → Q2 |
| `API key not found` | COMPLETE_GUIDE.md → Q3 |
| `plugin failed to load` | COMPLETE_GUIDE.md → Q4 |
| `Pass --to` | COMPLETE_GUIDE.md → Q5 |

## 🌐 外部资源

- **官方文档**: https://docs.openclaw.ai/
- **GitHub 仓库**: https://github.com/openclaw/openclaw
- **问题反馈**: https://github.com/openclaw/openclaw/issues

## 💡 建议阅读顺序

### 新手用户

1. QUICK_REFERENCE.md（5 分钟）
2. COMPLETE_GUIDE.md → 基本使用（15 分钟）
3. 实践操作（10 分钟）

### 需要深入了解

1. BUILD_RUN_GUIDE.md（了解构建过程）
2. GATEWAY_RUN_GUIDE.md（配置自动启动）
3. COMPLETE_GUIDE.md → 高级配置

### 故障排查

1. QUICK_REFERENCE.md → 故障排查
2. COMPLETE_GUIDE.md → 常见问题
3. 运行 `./openclaw.mjs doctor`

## ⚠️ 重要提示

1. **网关必须运行**：所有 OpenClaw 功能都依赖网关
2. **每次重启后**：需要运行 `./start-gateway.sh`（除非配置了 systemd 自启）
3. **RISC-V 平台**：已应用特定优化和补丁
4. **日志位置**：`~/.openclaw/logs/gateway.log`

## 🆘 获取帮助

1. **查看内置帮助**
   ```bash
   ./openclaw.mjs --help
   ./openclaw.mjs <command> --help
   ```

2. **运行诊断**
   ```bash
   ./openclaw.mjs doctor
   ```

3. **查看文档**
   - 优先查看 COMPLETE_GUIDE.md
   - 专题问题查看对应专题文档
   - 快速查询使用 QUICK_REFERENCE.md

4. **在线支持**
   - 官方文档：https://docs.openclaw.ai/
   - GitHub Issues：https://github.com/openclaw/openclaw/issues

---

**文档版本**: 2026.3.10
**OpenClaw 版本**: 2026.2.10 (74890a5)
**平台**: linux-riscv64
