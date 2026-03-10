# OpenClaw TUI 问题说明与解决方案

## 问题描述

运行 `./openclaw.mjs tui` 时出现错误：
```
TypeError: tui.addInputListener is not a function
```

或者：
```
SyntaxError: The requested module '@mariozechner/pi-ai' does not provide an export named 'getOAuthApiKey'
```

## 根本原因

**依赖版本不匹配**：
- OpenClaw 源代码使用了 `@mariozechner/pi-tui` **0.57.1** 的新 API
- 但 `package.json` 中声明的版本是 **0.52.9**（旧版本）
- 预构建的 `dist/` 文件与当前依赖版本不兼容

## 解决方案

### 方案 1：使用 Agent 命令（推荐临时方案）

TUI 主要用于交互式对话，可以用 `agent` 命令替代：

```bash
# 交互式对话
./openclaw.mjs agent --agent main

# 单次对话
./openclaw.mjs agent --agent main --message "你的问题"

# 指定会话
./openclaw.mjs agent --session-id my-session --message "继续之前的对话"
```

### 方案 2：完整重新构建（彻底解决）

⚠️ **注意**：完整构建可能因为 TypeScript 类型错误而失败（参见 BUILD_RUN_GUIDE.md）

```bash
# 1. 依赖已经更新（已完成）
# package.json 中的 pi-tui 系列已更新到 0.57.1

# 2. 重新安装依赖（已完成）
pnpm install --ignore-scripts

# 3. 重新应用 RISC-V 补丁（已完成）
node scripts/patch-rolldown-binding.mjs

# 4. 尝试完整构建
pnpm build
```

如果构建失败，尝试增量构建：

```bash
# 仅构建核心部分
pnpm exec tsdown

# 然后运行
pnpm dev tui
```

### 方案 3：使用开发模式（自动重建）

开发模式会自动检测代码变化并重新构建：

```bash
# 开发模式运行 TUI
pnpm dev tui

# 或直接使用 dev 脚本
pnpm tui:dev
```

**优点**：自动处理构建
**缺点**：首次启动较慢（需要完整构建）

## 当前状态

### ✅ 已完成的修复
- ✅ 更新 `package.json` 中的依赖版本到 0.57.1
- ✅ 重新安装依赖
- ✅ 应用 RISC-V 平台补丁

### ⏳ 待完成
- ⏳ 完整重新构建（因 TypeScript 类型错误可能失败）
- ⏳ 或使用开发模式自动构建

## 功能对比

| 功能 | TUI | Agent 命令 |
|------|-----|-----------|
| 交互式对话 | ✅ 全屏终端界面 | ✅ 命令行交互 |
| 历史记录 | ✅ 内置滚动查看 | ⚠️ 需手动查看日志 |
| 多会话管理 | ✅ 快速切换 | ✅ 通过 --session-id |
| 命令补全 | ✅ 内置 | ❌ |
| 语法高亮 | ✅ | ❌ |
| 快捷键 | ✅ | ❌ |
| 可用性 | ❌ 需重建 | ✅ 立即可用 |

## 临时替代方案

在 TUI 修复之前，推荐使用以下组合：

### 1. 交互式对话
```bash
# 启动交互式 Agent
./openclaw.mjs agent --agent main

# 或使用 readline 模式（如果可用）
./openclaw.mjs agent --agent main --interactive
```

### 2. 查看历史对话
```bash
# 查看会话历史
ls ~/.openclaw/agents/main/sessions/

# 读取会话内容
cat ~/.openclaw/agents/main/sessions/sessions.json | jq
```

### 3. 使用 Web Dashboard（如果可用）
```bash
# 打开 Web 控制面板
./openclaw.mjs dashboard
```

## 验证修复

修复完成后，测试 TUI：

```bash
# 测试 TUI 启动
./openclaw.mjs tui --message "测试消息"

# 如果成功，应该看到全屏终端界面
# 按 Ctrl+C 退出
```

## 已知问题

1. **RISC-V 平台构建限制**
   - 完整 TypeScript 构建可能因类型错误失败
   - 这不影响运行时功能
   - 使用开发模式可以绕过类型检查

2. **依赖版本同步**
   - pi-tui 系列包必须保持版本一致
   - 当前已统一为 0.57.1

3. **预构建版本问题**
   - `dist/` 中的预构建文件可能与依赖不匹配
   - 需要重新构建或使用开发模式

## 故障排查

### Q: `addInputListener is not a function`

**原因**：使用了旧版本的 pi-tui (0.52.9)

**解决**：
```bash
# 确认依赖版本
npm list @mariozechner/pi-tui

# 应该显示 0.57.1
# 如果不是，重新安装
pnpm install --ignore-scripts
```

### Q: `does not provide an export named 'getOAuthApiKey'`

**原因**：预构建文件与新依赖不兼容

**解决**：使用开发模式或重新构建
```bash
pnpm dev tui
```

### Q: 构建失败

**原因**：TypeScript 类型错误

**解决**：使用开发模式跳过严格类型检查
```bash
pnpm dev tui
```

## 推荐配置

在 TUI 完全修复之前，推荐使用配置：

```bash
# 1. 核心功能（可用）
./openclaw.mjs agent --agent main      # AI 对话
./openclaw.mjs gateway status          # 网关状态
./openclaw.mjs channels status         # 频道状态

# 2. TUI（修复中）
# 使用 pnpm dev tui 或等待修复

# 3. 管理功能（可用）
./start-gateway.sh                     # 网关管理
./gateway-status.sh                    # 状态检查
```

## 开发进度

- [x] 识别问题（依赖版本不匹配）
- [x] 更新 package.json
- [x] 重新安装依赖
- [x] 应用 RISC-V 补丁
- [ ] 完整重新构建（等待或使用开发模式）
- [ ] 验证 TUI 功能
- [ ] 更新文档

## 参考

- **构建指南**: BUILD_RUN_GUIDE.md
- **快速参考**: QUICK_REFERENCE.md
- **完整指南**: COMPLETE_GUIDE.md

---

**更新时间**: 2026-03-10
**状态**: 已识别问题并应用修复，等待完整重建验证
