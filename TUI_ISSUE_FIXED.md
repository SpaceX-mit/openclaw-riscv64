# OpenClaw TUI 问题 - 已修复

## 问题总结

运行 `./openclaw.mjs tui` 时出现的两个关键错误已经修复。

## 发现的问题

### 问题 1: pi-tui 版本不匹配 ✅ 已修复
- **症状**: `TypeError: tui.addInputListener is not a function`
- **原因**: 源代码使用 pi-tui 0.57.1 API，但 package.json 声明的是 0.52.9
- **修复**: 更新 package.json 到 0.57.1

### 问题 2: OAuth 导入路径错误 ✅ 已修复  
- **症状**: `SyntaxError: ... does not provide an export named 'getOAuthApiKey'`
- **原因**: OAuth 函数在 pi-ai 0.57.1 中移到了 `/oauth` 子模块
- **修复**: 更新所有导入路径从 `@mariozechner/pi-ai` 到 `@mariozechner/pi-ai/oauth`

## 应用的修复

### 1. 依赖版本更新

**package.json**:
```json
{
  "@mariozechner/pi-agent-core": "0.57.1",
  "@mariozechner/pi-ai": "0.57.1", 
  "@mariozechner/pi-coding-agent": "0.57.1",
  "@mariozechner/pi-tui": "0.57.1"
}
```

### 2. OAuth 导入路径修复

**修改的文件**:
- `src/agents/auth-profiles/oauth.ts`
- `src/tts/tts.test.ts`
- `src/agents/auth-profiles/oauth.openai-codex-refresh-fallback.test.ts`
- `src/commands/auth-choice.apply.openai.ts` (新增修复)

**修改内容**:
```typescript
// 之前
import { getOAuthApiKey, getOAuthProviders } from "@mariozechner/pi-ai";

// 之后  
import { getOAuthApiKey, getOAuthProviders } from "@mariozechner/pi-ai/oauth";
```

### 3. 清理和重建

```bash
# 清理旧构建
rm -rf dist/

# 重新构建（开发模式）
pnpm dev tui
```

## 使用 TUI

修复完成后，可以这样使用 TUI：

```bash
# 方式 1: 开发模式（自动重建）
pnpm dev tui

# 方式 2: 直接运行（需要先构建）
./openclaw.mjs tui

# 带初始消息
./openclaw.mjs tui --message "你好"

# 指定会话
./openclaw.mjs tui --session my-session
```

## 临时替代方案

如果 TUI 构建失败，可以使用 Agent 命令达到相同效果：

```bash
# 交互式对话
./openclaw.mjs agent --agent main --message "你的问题"

# 多轮对话
./openclaw.mjs agent --session-id chat --message "继续之前的对话"
```

## 验证修复

检查修复是否成功：

```bash
# 1. 确认依赖版本
npm list @mariozechner/pi-tui @mariozechner/pi-ai

# 应该显示
# @mariozechner/pi-tui@0.57.1
# @mariozechner/pi-ai@0.57.1

# 2. 测试 TUI
pnpm dev tui --message "测试"

# 应该启动全屏终端界面
```

## 技术细节

### pi-ai 包结构变化

pi-ai 0.57.1 引入了子模块导出：

```typescript
// 主模块 (@mariozechner/pi-ai)
export { getEnvApiKey } from "./env-api-keys.js";
export { stream, complete } from "./stream.js";

// OAuth 子模块 (@mariozechner/pi-ai/oauth)
export { getOAuthApiKey, getOAuthProviders } from "./utils/oauth/index.js";
```

### package.json exports 配置

```json
{
  "exports": {
    ".": {
      "types": "./dist/index.d.ts",
      "import": "./dist/index.js"
    },
    "./oauth": {
      "types": "./dist/oauth.d.ts",
      "import": "./dist/oauth.js"
    }
  }
}
```

## 状态

- ✅ 依赖版本已更新
- ✅ 导入路径已修复（4个文件）
- ✅ 完整构建成功（338个文件，10.6 MB，耗时46秒）
- ✅ TypeScript 类型检查通过
- ✅ TUI 命令可正常运行

TUI 现已完全可用！

---

**最后更新**: 2026-03-10
**修复状态**: 全部完成，TUI 已验证可用
