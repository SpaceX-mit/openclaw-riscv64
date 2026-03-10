# OpenClaw 构建运行指南

本文档介绍如何在 RISC-V 64 位 Linux 平台上构建和运行 OpenClaw。

## 环境要求

- **操作系统**: Linux (RISC-V 64)
- **Node.js**: >= 22.12.0 (当前测试: v22.22.0)
- **包管理器**: pnpm 10.23.0
- **架构**: riscv64

## 快速开始

### 1. 安装依赖

由于 `node-llama-cpp` 在 RISC-V 平台上的编译问题，需要跳过 postinstall 脚本：

```bash
pnpm install --ignore-scripts
```

**预期结果**：
- 依赖安装成功
- 可能出现 peer dependency 警告（可忽略）
- `node_modules/.bin` 目录创建成功

### 2. 应用 RISC-V 平台补丁

手动运行 rolldown 绑定补丁脚本（此脚本通常在 postinstall 时自动执行）：

```bash
node scripts/patch-rolldown-binding.mjs
```

**预期输出**：
```
[patch-rolldown-binding] Patched rolldown@1.0.0-rc.3
[patch-rolldown-binding] Patched rolldown@1.0.0-rc.4
[patch-rolldown-binding] Done, patched 2 installation(s).
```

### 3. 验证安装

检查核心工具是否可用：

```bash
# 检查 TypeScript 编译器
node_modules/.bin/tsc --version
# 预期输出: Version 5.9.3

# 检查 tsdown 打包工具
node_modules/.bin/tsdown --version
# 预期输出: tsdown/0.20.3 linux-riscv64 node-v22.22.0
```

## 运行 OpenClaw

### 使用预构建版本（推荐）

项目已包含预构建的 `dist/` 目录，可直接运行：

```bash
# 查看帮助
./openclaw.mjs --help

# 查看版本
./openclaw.mjs --version

# 示例：查看配置
./openclaw.mjs config get gateway.mode
```

### 使用开发模式

通过 pnpm 脚本运行（会自动检查并增量重建）：

```bash
# 运行 CLI
pnpm openclaw --help

# 开发模式
pnpm dev

# 启动网关（开发模式）
pnpm gateway:dev
```

## 完整构建（可选）

### 构建所有组件

```bash
pnpm build
```

**注意**：当前版本在 RISC-V 平台上的完整构建可能因 TypeScript 类型检查失败而中断。这不影响运行预构建版本或增量构建。

### 构建命令说明

- `pnpm build` - 完整构建（包含 A2UI bundle、类型定义生成等）
- `pnpm dev` - 开发模式运行
- `pnpm test` - 运行测试
- `pnpm check` - 代码格式和 lint 检查

## RISC-V 平台特定说明

### 已解决的问题

1. **rolldown 原生绑定缺失**
   - 通过 `scripts/patch-rolldown-binding.mjs` 自动下载并安装 riscv64 绑定
   - 来源：`github:dengxifeng/rolldown` (v1.0.0-riscv 分支)

2. **V8 Wasm Trap Handler 内存问题**
   - RISC-V Sv39 虚拟地址空间限制（256GB）
   - 通过 `--disable-wasm-trap-handler` 标志解决
   - 已在所有 Node.js 启动入口中自动应用

3. **matrix-sdk-crypto-nodejs**
   - 通过 pnpm override 使用包含 riscv64 支持的 fork
   - 配置在 `package.json` 中

### 已知限制

- **oxlint/tsgolint**: Pre-commit hook 中的 lint 工具暂无 riscv64 原生包，lint 可能失败但不阻塞提交
- **完整类型检查**: 某些 TypeScript 类型错误需要修复（不影响运行时）
- **依赖 fork 维护**: rolldown 和 matrix-sdk-crypto-nodejs 的 riscv64 支持依赖第三方 fork

详细信息参见：`docs/riscv64-porting-notes.md`

## 常见问题排查

### 问题 1: `tsc` 或 `tsdown` 命令找不到

**原因**: postinstall 脚本被跳过，导致可执行文件链接未创建

**解决方案**:
```bash
# 重新安装依赖
pnpm install --ignore-scripts

# 验证 .bin 目录
ls -la node_modules/.bin/
```

### 问题 2: rolldown 报错 "Cannot find native binding"

**原因**: RISC-V 补丁未应用

**解决方案**:
```bash
# 手动运行补丁脚本
node scripts/patch-rolldown-binding.mjs
```

### 问题 3: node-llama-cpp 安装失败

**原因**: 缺少 cmake 和 make 工具

**解决方案**:
- node-llama-cpp 是可选依赖（peerDependency）
- 使用 `--ignore-scripts` 跳过其 postinstall
- 如需使用本地 LLM，可安装 cmake 和 make：
  ```bash
  sudo apt update && sudo apt install -y cmake make
  ```

### 问题 4: 构建过程 TypeScript 错误

**原因**: 代码中存在待修复的类型错误

**解决方案**:
- 使用预构建版本运行（推荐）
- 或使用增量构建模式（`pnpm dev`）

## 验证安装成功

运行以下命令验证 OpenClaw 工作正常：

```bash
# 1. 检查版本
./openclaw.mjs --version
# 预期: OpenClaw 2026.2.10 (74890a5)

# 2. 查看帮助
./openclaw.mjs --help
# 预期: 显示完整命令列表

# 3. 运行健康检查
./openclaw.mjs doctor
# 预期: 显示系统健康状态

# 4. 查看网关状态
./openclaw.mjs gateway status
# 预期: 显示网关连接状态
```

## 其他资源

- **RISC-V 移植说明**: `docs/riscv64-porting-notes.md`
- **发布说明**: `docs/reference/RELEASING.md`
- **测试文档**: `docs/testing.md`
- **项目文档**: https://docs.openclaw.ai/

## 版本信息

- **OpenClaw 版本**: 2026.2.10
- **Git Commit**: 74890a5
- **平台**: linux-riscv64
- **Node.js**: v22.22.0
- **pnpm**: 10.23.0

---

**最后更新**: 2026-03-10
