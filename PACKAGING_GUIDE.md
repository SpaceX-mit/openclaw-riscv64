# OpenClaw RISC-V 64 完整编包流程指南

**文档版本**: 1.0
**目标平台**: Linux RISC-V 64
**OpenClaw 版本**: 2026.3.9-riscv64
**创建日期**: 2026-03-10

---

## 📋 目录

1. [环境准备](#1-环境准备)
2. [源码获取](#2-源码获取)
3. [RISC-V 平台修复](#3-risc-v-平台修复)
4. [构建项目](#4-构建项目)
5. [创建 npm 包](#5-创建-npm-包)
6. [创建完整安装包](#6-创建完整安装包)
7. [验证安装包](#7-验证安装包)
8. [分发准备](#8-分发准备)
9. [故障排查](#9-故障排查)

---

## 1. 环境准备

### 1.1 系统要求

```bash
# 检查系统架构
uname -m
# 输出: riscv64

# 检查操作系统
cat /etc/os-release
# 推荐: Bianbu Linux, Debian, Ubuntu (RISC-V 版本)
```

### 1.2 必需软件

| 软件 | 最低版本 | 推荐版本 | 检查命令 |
|------|----------|----------|----------|
| **Node.js** | 22.0.0 | 22.22.0+ | `node -v` |
| **pnpm** | 9.0.0 | 10.23.0+ | `pnpm -v` |
| **Git** | 2.0+ | 最新 | `git --version` |
| **tar** | - | - | `tar --version` |
| **sha256sum** | - | - | `sha256sum --version` |

### 1.3 安装依赖

```bash
# 安装 Node.js 22 (如果没有)
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs

# 安装 pnpm
curl -fsSL https://get.pnpm.io/install.sh | sh -

# 验证安装
node -v && pnpm -v
```

### 1.4 磁盘空间

确保有足够的磁盘空间：

```bash
df -h .
```

**最低要求**:
- 源码: ~500 MB
- node_modules: ~2 GB
- 构建输出: ~150 MB
- 安装包: ~100 MB
- **总计**: 至少 3 GB 可用空间

---

## 2. 源码获取

### 2.1 克隆仓库

```bash
# 克隆官方仓库
git clone https://github.com/openclaw/openclaw.git
cd openclaw

# 检查当前状态
git log --oneline -1
git describe --tags --always
```

### 2.2 选择版本

```bash
# 查看可用标签
git tag --sort=-version:refname | head -10

# 选项 A: 使用最新标签
git checkout v2026.3.8

# 选项 B: 使用主分支（开发版）
git checkout main

# 选项 C: 使用特定 commit（本次示例）
# 当前在 main 分支，commit 74890a509
```

### 2.3 更新版本号

**重要**: 确保 `package.json` 版本号与实际代码匹配。

```bash
# 检查当前版本
grep '"version"' package.json

# 更新版本号（如果需要）
# 编辑 package.json，将 version 改为合适的值
# 例如: "version": "2026.3.9-riscv64"
```

**版本号命名建议**:
- 基于官方标签: `2026.3.8-riscv64`
- 基于开发版本: `2026.3.9-riscv64` 或 `2026.3.9-dev.1`
- 包含平台标识: `-riscv64` 后缀

---

## 3. RISC-V 平台修复

### 3.1 依赖版本更新

**问题**: TUI 相关依赖版本不匹配

**修复步骤**:

1. **编辑 package.json**

```bash
# 找到以下依赖并更新到 0.57.1
"@mariozechner/pi-agent-core": "0.57.1",
"@mariozechner/pi-ai": "0.57.1",
"@mariozechner/pi-coding-agent": "0.57.1",
"@mariozechner/pi-tui": "0.57.1"
```

2. **重新安装依赖**

```bash
pnpm install --ignore-scripts
```

**为什么使用 `--ignore-scripts`?**
- 跳过 postinstall 脚本
- 避免原生模块编译失败（如 node-llama-cpp）
- 这些模块不影响核心功能

### 3.2 OAuth 导入路径修复

**问题**: pi-ai 0.57.1 将 OAuth 函数移到了 `/oauth` 子模块

**需要修复的文件**:

1. **src/agents/auth-profiles/oauth.ts**

```typescript
// 修改前
import { getOAuthApiKey, getOAuthProviders, ... } from "@mariozechner/pi-ai";

// 修改后
import { getOAuthApiKey, getOAuthProviders, ... } from "@mariozechner/pi-ai/oauth";
```

2. **src/commands/auth-choice.apply.openai.ts**

```typescript
// 修改前
import { loginOpenAICodex } from "@mariozechner/pi-ai";

// 修改后
import { loginOpenAICodex } from "@mariozechner/pi-ai/oauth";
```

3. **src/agents/auth-profiles/oauth.openai-codex-refresh-fallback.test.ts**

```typescript
// 修改前
vi.mock("@mariozechner/pi-ai", async () => { ... });

// 修改后
vi.mock("@mariozechner/pi-ai/oauth", async () => { ... });
```

4. **src/tts/tts.test.ts**

```typescript
// 添加单独的 OAuth mock
vi.mock("@mariozechner/pi-ai/oauth", () => ({
  getOAuthProviders: () => [],
  getOAuthApiKey: vi.fn(async () => null),
}));
```

### 3.3 应用 Rolldown RISC-V Binding

**问题**: 官方 rolldown 没有 RISC-V native binding

**解决方案**: 使用补丁脚本

```bash
# 补丁脚本已在仓库中: scripts/patch-rolldown-binding.mjs
# 安装后运行此脚本会自动下载 RISC-V binding

# 查看脚本内容
cat scripts/patch-rolldown-binding.mjs
```

**脚本功能**:
- 从 https://github.com/dengxifeng/rolldown 下载 RISC-V binding
- 安装到 `node_modules/@rolldown/binding-linux-riscv64-gnu/`
- 验证安装成功

---

## 4. 构建项目

### 4.1 完整构建

```bash
# 运行完整构建
pnpm build
```

**构建过程**:
1. `pnpm canvas:a2ui:bundle` - A2UI 前端打包
2. `tsdown` - TypeScript 编译到 dist/
3. `pnpm build:plugin-sdk:dts` - 生成类型定义
4. `scripts/write-build-info.ts` - 写入版本信息
5. `pnpm ui:build` - 控制面板 UI 构建

**预期输出**:
```
✔ Build complete in 45000ms
338 files, total: 10643.33 kB
```

### 4.2 验证构建

```bash
# 检查 dist 目录
ls -lh dist/

# 验证关键文件
ls dist/entry.js dist/index.js dist/build-info.json

# 检查版本信息
cat dist/build-info.json

# 测试运行
./openclaw.mjs --version
```

**预期输出**:
```json
{
  "version": "2026.3.9-riscv64",
  "commit": "74890a509c03ba5535b2849be45aed7768f67642",
  "builtAt": "2026-03-10T04:03:39.704Z"
}
```

### 4.3 构建故障排查

**问题 A: TypeScript 类型错误**

```bash
# 如果遇到类型错误，使用开发模式
pnpm dev

# 或跳过类型检查
pnpm exec tsdown --skip-typecheck
```

**问题 B: 内存不足**

```bash
# 设置 Node.js 内存限制
export NODE_OPTIONS="--max-old-space-size=4096"

# 重新构建
pnpm build
```

**问题 C: Rolldown binding 错误**

```bash
# 手动应用补丁
node scripts/patch-rolldown-binding.mjs

# 验证
ls node_modules/@rolldown/binding-linux-riscv64-gnu/
```

---

## 5. 创建 npm 包

### 5.1 准备打包

```bash
# 确保构建完成
ls dist/entry.js || pnpm build

# 检查 package.json 文件白名单
grep -A 10 '"files"' package.json
```

**package.json 应包含**:
```json
{
  "files": [
    "assets/",
    "CHANGELOG.md",
    "dist/",
    "docs/",
    "extensions/",
    "LICENSE",
    "openclaw.mjs",
    "README.md",
    "skills/"
  ]
}
```

### 5.2 执行打包

```bash
# 创建目标目录
mkdir -p /tmp/openclaw-package

# 运行 npm pack
npm pack --pack-destination /tmp/openclaw-package

# 查看结果
ls -lh /tmp/openclaw-package/
```

**预期输出**:
```
openclaw-2026.3.9-riscv64.tgz  (约 35 MB)
```

### 5.3 检查 npm 包内容

```bash
# 查看包信息
npm pack --dry-run | tail -20

# 或解压查看
tar -tzf /tmp/openclaw-package/openclaw-2026.3.9-riscv64.tgz | head -50
```

**关键检查点**:
- ✅ package/dist/ 目录存在
- ✅ package/openclaw.mjs 存在
- ✅ package/skills/ 目录存在
- ✅ package/extensions/ 目录存在
- ✅ 没有包含 node_modules/
- ✅ 没有包含 .git/

---

## 6. 创建完整安装包

### 6.1 准备安装包目录

```bash
# 创建工作目录
mkdir -p /tmp/openclaw-riscv64-package
cd /tmp/openclaw-riscv64-package
```

### 6.2 复制必需文件

```bash
# 复制 npm 包
cp /tmp/openclaw-package/openclaw-2026.3.9-riscv64.tgz .

# 复制补丁脚本
cp /path/to/openclaw/scripts/patch-rolldown-binding.mjs .

# 复制技术说明
cp /path/to/openclaw/docs/riscv64-porting-notes.md .
```

### 6.3 创建安装脚本

创建 `install-riscv64.sh`:

```bash
#!/bin/bash
# OpenClaw RISC-V 64 安装脚本
# 版本: 2026.3.9-riscv64

set -e

echo "========================================="
echo "OpenClaw RISC-V 64 安装脚本"
echo "版本: 2026.3.9-riscv64"
echo "========================================="

# ... (完整脚本见附录 A)

chmod +x install-riscv64.sh
```

### 6.4 创建文档

**README.md** - 完整使用指南:
- 安装说明
- 系统要求
- 使用方法
- 故障排查

**INSTALL_CHECKLIST.md** - 安装验证清单:
- 安装前检查
- 安装步骤验证
- 功能测试

**PACKAGE_INFO.md** - 安装包信息:
- 版本信息
- 文件清单
- 快速开始

### 6.5 目录结构

最终目录应包含：

```
openclaw-riscv64-package/
├── install-riscv64.sh              # 自动安装脚本 ⭐
├── openclaw-2026.3.9-riscv64.tgz  # npm 包
├── patch-rolldown-binding.mjs      # RISC-V 补丁
├── README.md                       # 使用指南
├── INSTALL_CHECKLIST.md            # 验证清单
├── PACKAGE_INFO.md                 # 包信息
└── riscv64-porting-notes.md        # 技术说明
```

### 6.6 创建压缩包

```bash
# 返回上级目录
cd /tmp

# 创建 tar.gz 压缩包
tar -czf openclaw-2026.3.9-riscv64-complete.tar.gz openclaw-riscv64-package/

# 查看大小
ls -lh openclaw-2026.3.9-riscv64-complete.tar.gz
```

### 6.7 生成校验和

```bash
# 生成 SHA256 校验和
sha256sum openclaw-2026.3.9-riscv64-complete.tar.gz > \
  openclaw-2026.3.9-riscv64-complete.tar.gz.sha256

# 查看校验和
cat openclaw-2026.3.9-riscv64-complete.tar.gz.sha256
```

**输出示例**:
```
ce288e53845a322ccf0e3cc0066b15baf4701c0f7ccb7d4baa3c9b231ca09488  openclaw-2026.3.9-riscv64-complete.tar.gz
```

---

## 7. 验证安装包

### 7.1 校验和验证

```bash
# 验证完整性
sha256sum -c openclaw-2026.3.9-riscv64-complete.tar.gz.sha256

# 预期输出
# openclaw-2026.3.9-riscv64-complete.tar.gz: OK
```

### 7.2 解压测试

```bash
# 创建测试目录
mkdir -p /tmp/test-install
cd /tmp/test-install

# 解压
tar -xzf /tmp/openclaw-2026.3.9-riscv64-complete.tar.gz

# 检查内容
ls openclaw-riscv64-package/
```

### 7.3 安装测试

```bash
# 进入解压目录
cd openclaw-riscv64-package

# 运行安装脚本
chmod +x install-riscv64.sh
./install-riscv64.sh

# 选择安装方式（推荐本地安装用于测试）
# 选择: 2) 本地安装
```

### 7.4 功能验证

```bash
# 验证版本
openclaw --version
# 预期: OpenClaw 2026.3.9-riscv64 (74890a5)

# 验证 rolldown binding
ls $(npm root -g)/openclaw/node_modules/@rolldown/binding-linux-riscv64-gnu/

# 测试配置向导
openclaw onboard --help

# 测试 TUI
openclaw tui --help

# 测试 Agent
openclaw agent --help
```

### 7.5 清理测试环境

```bash
# 如果测试使用本地安装
rm -rf /tmp/test-install

# 如果测试使用全局安装
sudo npm uninstall -g openclaw
```

---

## 8. 分发准备

### 8.1 最终文件清单

准备分发的文件：

```bash
# 主安装包
openclaw-2026.3.9-riscv64-complete.tar.gz         # 34 MB

# 校验和文件
openclaw-2026.3.9-riscv64-complete.tar.gz.sha256  # 108 字节
```

### 8.2 创建发布说明

创建 `RELEASE_NOTES.md`:

```markdown
# OpenClaw 2026.3.9-riscv64 发布说明

**发布日期**: 2026-03-10
**平台**: Linux RISC-V 64
**基于**: OpenClaw v2026.3.8 + 8 commits

## 新特性

- RISC-V 64 平台原生支持
- 完整的 TUI 界面
- 自动化安装脚本

## RISC-V 特定修复

1. 更新 pi-tui 系列依赖到 0.57.1
2. 修复 OAuth 导入路径
3. 包含 Rolldown RISC-V binding 补丁
4. 优化内存使用和性能

## 安装方法

见 README.md

## 已知问题

- 部分可选依赖的原生模块无法编译（不影响核心功能）
- 建议使用 --max-old-space-size=4096 设置内存限制

## 校验和

SHA256: ce288e53845a322ccf0e3cc0066b15baf4701c0f7ccb7d4baa3c9b231ca09488
```

### 8.3 上传准备

**选项 A: GitHub Release**

```bash
# 创建 Git 标签
git tag -a v2026.3.9-riscv64 -m "RISC-V 64 release"
git push origin v2026.3.9-riscv64

# 使用 GitHub 网页界面创建 Release
# 上传文件:
# - openclaw-2026.3.9-riscv64-complete.tar.gz
# - openclaw-2026.3.9-riscv64-complete.tar.gz.sha256
# - RELEASE_NOTES.md
```

**选项 B: 网盘/服务器**

```bash
# 上传到网盘或文件服务器
# 提供下载链接和校验和

# 下载说明示例:
# wget https://example.com/openclaw-2026.3.9-riscv64-complete.tar.gz
# wget https://example.com/openclaw-2026.3.9-riscv64-complete.tar.gz.sha256
# sha256sum -c openclaw-2026.3.9-riscv64-complete.tar.gz.sha256
```

### 8.4 用户下载指南

提供给用户的下载验证流程：

```bash
# 1. 下载文件
wget https://example.com/openclaw-2026.3.9-riscv64-complete.tar.gz
wget https://example.com/openclaw-2026.3.9-riscv64-complete.tar.gz.sha256

# 2. 验证完整性
sha256sum -c openclaw-2026.3.9-riscv64-complete.tar.gz.sha256

# 3. 解压
tar -xzf openclaw-2026.3.9-riscv64-complete.tar.gz

# 4. 安装
cd openclaw-riscv64-package
chmod +x install-riscv64.sh
./install-riscv64.sh
```

---

## 9. 故障排查

### 9.1 构建问题

#### 问题: TypeScript 编译错误

```bash
# 症状
Error: Type 'X' is not assignable to type 'Y'

# 解决
# 跳过类型检查（不影响运行时）
pnpm exec tsdown --skip-typecheck
```

#### 问题: 内存不足

```bash
# 症状
FATAL ERROR: Reached heap limit

# 解决
export NODE_OPTIONS="--max-old-space-size=4096"
pnpm build
```

#### 问题: Rolldown binding 缺失

```bash
# 症状
Cannot find module '@rolldown/binding-linux-riscv64-gnu'

# 解决
node scripts/patch-rolldown-binding.mjs
```

### 9.2 打包问题

#### 问题: npm pack 生成过大的包

```bash
# 症状
package size: 500 MB (预期 ~35 MB)

# 原因
包含了不应该打包的文件（如 node_modules）

# 解决
# 检查 package.json files 字段
# 确保 .npmignore 或 .gitignore 正确设置
```

#### 问题: 缺少必要文件

```bash
# 症状
安装后缺少 dist/ 目录

# 解决
# 确保 package.json 的 files 字段包含 "dist/"
# 确保构建已完成
ls dist/entry.js
```

### 9.3 验证问题

#### 问题: 校验和不匹配

```bash
# 症状
sha256sum: WARNING: 1 computed checksum did NOT match

# 原因
- 文件下载不完整
- 文件被修改
- 传输过程中损坏

# 解决
重新下载或重新传输文件
```

#### 问题: 安装脚本权限错误

```bash
# 症状
Permission denied: ./install-riscv64.sh

# 解决
chmod +x install-riscv64.sh
```

---

## 附录 A: 完整安装脚本模板

```bash
#!/bin/bash
# OpenClaw RISC-V 64 安装脚本
# 版本: 2026.3.9-riscv64
# 平台: Linux RISC-V 64

set -e

VERSION="2026.3.9-riscv64"
PACKAGE_NAME="openclaw-${VERSION}.tgz"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================="
echo "OpenClaw RISC-V 64 安装脚本"
echo "版本: ${VERSION}"
echo "========================================="
echo

# 架构检查
check_architecture() {
    local arch=$(uname -m)
    if [ "$arch" != "riscv64" ]; then
        echo -e "${YELLOW}警告: 当前架构是 $arch${NC}"
        read -p "继续安装? (y/N) " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
    fi
    echo -e "${GREEN}✓ RISC-V 64 架构${NC}"
}

# Node.js 版本检查
check_nodejs() {
    if ! command -v node &> /dev/null; then
        echo -e "${RED}✗ Node.js 未安装${NC}"
        exit 1
    fi

    local version=$(node -v | sed 's/v//' | cut -d. -f1)
    if [ "$version" -lt 22 ]; then
        echo -e "${RED}✗ Node.js 版本过低 (需要 22+)${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Node.js $(node -v)${NC}"
}

# 主安装流程
main() {
    check_architecture
    check_nodejs

    # ... 安装逻辑 ...

    echo "安装完成！"
}

main "$@"
```

---

## 附录 B: 版本号命名规范

### 格式

```
<major>.<minor>.<patch>[-<prerelease>][+<platform>]
```

### 示例

| 版本号 | 说明 |
|--------|------|
| `2026.3.9-riscv64` | RISC-V 正式版 |
| `2026.3.9-beta.1-riscv64` | RISC-V Beta 版 |
| `2026.3.9-dev.20260310` | 开发版 + 日期 |
| `2026.3.8-riscv64.1` | 基于 v2026.3.8 的第一个 RISC-V 版本 |

### 建议

- ✅ 包含平台标识 `-riscv64`
- ✅ 使用语义化版本号
- ✅ 开发版使用 `-dev` 或 `-beta`
- ❌ 不要与官方版本号完全相同

---

## 附录 C: 文件大小参考

| 组件 | 大小 | 说明 |
|------|------|------|
| **源码** | ~50 MB | Git 仓库 |
| **node_modules** | ~2 GB | 全部依赖 |
| **dist/** | ~11 MB | 构建输出 |
| **npm 包 (.tgz)** | ~35 MB | 压缩的 npm 包 |
| **完整安装包** | ~34 MB | tar.gz 压缩包 |
| **校验和文件** | 108 字节 | SHA256 |

---

## 附录 D: 时间估算

| 步骤 | 预计时间 | 说明 |
|------|----------|------|
| 克隆仓库 | 5-10 分钟 | 取决于网络速度 |
| 安装依赖 | 10-20 分钟 | `pnpm install` |
| 应用修复 | 5-10 分钟 | 手动编辑文件 |
| 构建项目 | 1-2 分钟 | `pnpm build` |
| 创建 npm 包 | 1-2 分钟 | `npm pack` |
| 创建完整包 | 5-10 分钟 | 准备文档和脚本 |
| 验证测试 | 5-10 分钟 | 完整性和功能测试 |
| **总计** | **30-60 分钟** | 首次完整流程 |

---

## 总结

完整的编包流程包括：

1. ✅ **准备环境** - Node.js 22+, pnpm, Git
2. ✅ **获取源码** - 克隆仓库，选择版本
3. ✅ **应用修复** - RISC-V 特定修复（依赖、导入、binding）
4. ✅ **构建项目** - `pnpm build` 生成 dist/
5. ✅ **创建 npm 包** - `npm pack` 生成 .tgz
6. ✅ **完整安装包** - 打包所有必要文件
7. ✅ **生成校验和** - SHA256 验证
8. ✅ **验证测试** - 确保功能正常
9. ✅ **准备分发** - 文档、说明、上传

关键要点：
- 🔧 RISC-V 需要特定的修复和补丁
- 📦 提供完整安装包 + 校验和文件
- ✅ 充分测试验证
- 📖 提供详细文档

---

**文档维护**: 如有更新或改进，请编辑此文档。
**问题反馈**: https://github.com/openclaw/openclaw/issues
