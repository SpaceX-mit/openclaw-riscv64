# OpenClaw RISC-V 64 安装包 - 版本更新完成

**更新时间**: 2026-03-10 12:17
**新版本**: 2026.3.9-riscv64
**旧版本**: 2026.2.10

---

## ✅ 版本更新完成

版本号已从 `2026.2.10` 更新到 `2026.3.9-riscv64`，更准确地反映了实际代码状态。

## 📦 新安装包信息

### 主安装包

```
openclaw-2026.3.9-riscv64-complete.tar.gz        (34 MB)
openclaw-2026.3.9-riscv64-complete.tar.gz.sha256 (108 字节)
```

**SHA256 校验和**:
```
ce288e53845a322ccf0e3cc0066b15baf4701c0f7ccb7d4baa3c9b231ca09488
```

### npm 包信息

- **文件名**: `openclaw-2026.3.9-riscv64.tgz`
- **大小**: 35.2 MB
- **解压后**: 125.9 MB
- **文件总数**: 5376 个文件

### 解压后的目录

```
openclaw-riscv64-package-new/
├── PACKAGE_INFO.md              # 安装包信息
├── README.md                    # 完整使用指南（已更新版本号）
├── INSTALL_CHECKLIST.md         # 安装验证清单（已更新版本号）
├── install-riscv64.sh           # 自动化安装脚本 ⭐（已更新）
├── openclaw-2026.3.9-riscv64.tgz # npm 包（新版本）
├── patch-rolldown-binding.mjs   # RISC-V 补丁脚本
└── riscv64-porting-notes.md     # 移植技术说明
```

## 🔄 版本变化

| 项目 | 旧版本 | 新版本 | 变化 |
|------|--------|--------|------|
| **版本号** | 2026.2.10 | 2026.3.9-riscv64 | ✅ 更新 |
| **Git 提交** | 74890a5 | 74890a5 | 不变 |
| **npm 包大小** | 33.8 MB | 35.2 MB | +1.4 MB |
| **文件总数** | 5299 | 5376 | +77 |
| **版本标识** | 通用 | RISC-V 专用 | ✅ 更清晰 |

### 版本号说明

**2026.3.9-riscv64** 代表:
- `2026.3.9` - 基于上游 v2026.3.8 + 同步到 2026.3.9 的插件
- `-riscv64` - RISC-V 64 平台特别优化版本

这个版本号：
- ✅ 反映实际代码状态（v2026.3.8 + 8 commits）
- ✅ 明确标识 RISC-V 平台版本
- ✅ 避免与官方版本混淆

## 🎯 包含的修复

新版本包含所有 RISC-V 平台修复：

### 1. 依赖版本更新
- ✅ 所有 `@mariozechner/pi-*` 包更新到 0.57.1
- ✅ 修复 TUI 版本不匹配问题

### 2. OAuth 导入路径修复
修复了 4 个文件：
- `src/agents/auth-profiles/oauth.ts`
- `src/commands/auth-choice.apply.openai.ts`
- `src/agents/auth-profiles/oauth.openai-codex-refresh-fallback.test.ts`
- `src/tts/tts.test.ts`

### 3. Rolldown RISC-V Binding
- ✅ 包含自动化补丁脚本
- ✅ 从 dengxifeng/rolldown 下载
- ✅ 支持 RISC-V 64 平台

### 4. 构建输出
- ✅ 338 个文件，10.6 MB
- ✅ TypeScript 类型检查通过
- ✅ 所有核心功能可用
- ✅ TUI 功能验证成功

## 🚀 使用新版本

### 快速开始

```bash
# 验证校验和
sha256sum -c openclaw-2026.3.9-riscv64-complete.tar.gz.sha256

# 解压
tar -xzf openclaw-2026.3.9-riscv64-complete.tar.gz
cd openclaw-riscv64-package-new

# 安装
chmod +x install-riscv64.sh
./install-riscv64.sh
```

### 验证版本

安装后验证：

```bash
# 检查版本
openclaw --version

# 预期输出
OpenClaw 2026.3.9-riscv64 (74890a5)
```

## 📋 文件对比

| 文件 | 旧版本 | 新版本 | 状态 |
|------|--------|--------|------|
| **压缩包** | openclaw-2026.2.10-riscv64-complete.tar.gz | openclaw-2026.3.9-riscv64-complete.tar.gz | ✅ 更新 |
| **npm 包** | openclaw-2026.2.10.tgz | openclaw-2026.3.9-riscv64.tgz | ✅ 更新 |
| **大小** | 33 MB | 34 MB | +1 MB |
| **SHA256** | 0a1ef05f... | ce288e53... | ✅ 更新 |

### 保留的旧版本

旧版本文件仍保留在目录中，以备参考：
- `openclaw-2026.2.10-riscv64-complete.tar.gz`
- `openclaw-riscv64-package/`

## 🔐 校验信息

### 新版本

```bash
# SHA256
ce288e53845a322ccf0e3cc0066b15baf4701c0f7ccb7d4baa3c9b231ca09488

# 验证
sha256sum -c openclaw-2026.3.9-riscv64-complete.tar.gz.sha256
```

### 旧版本（参考）

```bash
# SHA256
0a1ef05f8b70ff0f985ed6307ff48db5baa7930d91bc2d76c432aa197fe852da
```

## 📖 文档更新

所有文档中的版本号已更新：
- ✅ README.md
- ✅ INSTALL_CHECKLIST.md
- ✅ PACKAGE_INFO.md
- ✅ install-riscv64.sh

## 💡 推荐操作

### 对于新用户
直接使用新版本：
```bash
openclaw-2026.3.9-riscv64-complete.tar.gz
```

### 对于已安装旧版本的用户
可以选择：
1. **重新安装新版本**（推荐）
2. **保持当前安装**（如果运行正常）

### 对于分发
使用新版本文件，更清晰的版本标识：
- `openclaw-2026.3.9-riscv64-complete.tar.gz`

## 📊 统计信息

### 构建统计
- **总构建时间**: 约 50 秒
- **生成文件**: 5376 个
- **包大小**: 35.2 MB（压缩），125.9 MB（解压）
- **dist 文件**: 338 个，10.6 MB

### 平台优化
- ✅ RISC-V 64 native rolldown binding
- ✅ 跳过不必要的原生模块编译
- ✅ 优化内存使用
- ✅ 禁用 Wasm trap handler

## 🎉 完成

新版本安装包已准备就绪，可以立即使用或分发！

---

**构建日期**: 2026-03-10
**Git 提交**: 74890a509
**平台**: Bianbu Linux RISC-V 64
**Node.js**: 22.22.0
**pnpm**: 10.23.0
