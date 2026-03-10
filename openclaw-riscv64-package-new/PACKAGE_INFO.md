# OpenClaw 2026.3.9-riscv64 RISC-V 64 完整安装包

**构建日期**: 2026-03-10
**版本**: 2026.3.9-riscv64
**Git 提交**: 74890a5
**平台**: Linux RISC-V 64

## 📦 安装包信息

### 文件清单

```
openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz    (33 MB)
│
├── openclaw-2026.3.9-riscv64.tgz                    # npm 包 (33 MB)
├── install-riscv64.sh                        # 自动安装脚本 (可执行)
├── patch-rolldown-binding.mjs                # RISC-V 补丁脚本
├── riscv64-porting-notes.md                  # 移植技术说明
├── README.md                                 # 完整使用指南
└── INSTALL_CHECKLIST.md                      # 安装验证清单
```

### 校验和

**SHA256**:
```
51a8a121fc7bf325c8dd454635dc9cdee7047c6547e7237cad98672eaaca4aab  openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz
```

验证方法:
```bash
sha256sum -c openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz.sha256
```

## 🚀 快速开始

### 1. 下载并解压

```bash
# 下载安装包
wget https://example.com/openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz

# 验证校验和
sha256sum openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz
# 应该匹配: 51a8a121fc7bf325c8dd454635dc9cdee7047c6547e7237cad98672eaaca4aab

# 解压
tar -xzf openclaw-2026.3.9-riscv64-riscv64-complete.tar.gz
cd openclaw-riscv64-package
```

### 2. 运行自动安装

```bash
chmod +x install-riscv64.sh
./install-riscv64.sh
```

安装脚本会：
- ✅ 检查系统架构和 Node.js 版本
- ✅ 选择安装方式（全局/本地/用户目录）
- ✅ 安装 OpenClaw npm 包
- ✅ 应用 RISC-V 平台补丁
- ✅ 验证安装结果
- ✅ 显示后续步骤

### 3. 初始配置

```bash
# 运行配置向导
openclaw onboard

# 按照提示完成配置
```

### 4. 启动使用

```bash
# 启动网关
openclaw gateway run --bind loopback --port 18789

# 在另一个终端测试 AI 对话
openclaw agent --message "你好，介绍一下 OpenClaw"

# 或使用交互式 TUI
openclaw tui
```

## 📋 系统要求

| 项目 | 要求 | 推荐 |
|------|------|------|
| **架构** | RISC-V 64 (riscv64) | - |
| **Node.js** | >= 22.0.0 | 22.22.0+ |
| **内存** | >= 2GB | 4GB+ |
| **磁盘空间** | >= 500MB | 1GB+ |
| **操作系统** | Linux | Bianbu/Debian/Ubuntu |

## 🔧 RISC-V 特别说明

### 已解决的问题

1. **✅ TUI 版本不匹配**
   - 问题: pi-tui 0.52.9 vs 源代码需要 0.57.1
   - 解决: 已更新所有 pi-* 依赖到 0.57.1

2. **✅ OAuth 导入路径错误**
   - 问题: OAuth 函数在 pi-ai 0.57.1 中移到 /oauth 子模块
   - 解决: 修复了 4 个文件的导入路径

3. **✅ Rolldown Native Binding 缺失**
   - 问题: 官方版本无 RISC-V binding
   - 解决: 包含自动补丁脚本

4. **✅ Wasm Trap Handler 地址空间问题**
   - 问题: RISC-V Sv39 虚拟地址空间限制
   - 解决: 使用 --disable-wasm-trap-handler 标志

### 应用的修复

**修改的文件**:
- `package.json` - 更新依赖版本
- `src/agents/auth-profiles/oauth.ts` - OAuth 导入路径
- `src/commands/auth-choice.apply.openai.ts` - OAuth 导入路径
- `src/agents/auth-profiles/oauth.openai-codex-refresh-fallback.test.ts` - 测试 mock
- `src/tts/tts.test.ts` - 测试 mock

**构建结果**:
- ✅ 338 个文件 (10.6 MB)
- ✅ TypeScript 类型检查通过
- ✅ 所有核心功能可用
- ✅ TUI 验证成功

## 📖 文档索引

| 文档 | 说明 |
|------|------|
| `README.md` | 完整使用指南和故障排查 |
| `INSTALL_CHECKLIST.md` | 安装验证清单 |
| `riscv64-porting-notes.md` | RISC-V 移植技术细节 |
| `install-riscv64.sh` | 自动化安装脚本 (源代码) |
| `patch-rolldown-binding.mjs` | Rolldown 补丁脚本 (源代码) |

## 🔗 在线资源

- **官方文档**: https://docs.openclaw.ai/
- **GitHub 仓库**: https://github.com/openclaw/openclaw
- **问题反馈**: https://github.com/openclaw/openclaw/issues
- **RISC-V 相关讨论**: 可以在 Issue 中搜索 "riscv"

## ⚠️ 已知限制

1. **原生模块编译**
   - `node-llama-cpp` 等可选依赖无法编译
   - 不影响核心功能，使用 `--ignore-scripts` 跳过

2. **Wasm 性能**
   - 某些 Wasm 优化在 RISC-V 上可能受限
   - 对日常使用影响不大

3. **内存使用**
   - RISC-V 平台建议使用 `--max-old-space-size=4096`
   - 大型会话可能需要更多内存

## 🆘 支持

遇到问题？

1. **查阅文档**: 先阅读 README.md 和故障排查部分
2. **运行检查清单**: 使用 INSTALL_CHECKLIST.md 逐项验证
3. **查看日志**: `~/.openclaw/logs/gateway.log`
4. **GitHub Issue**: 提供详细的错误信息和系统信息

## 📝 变更历史

### 2026.3.9-riscv64 (2026-03-10)

**新增**:
- ✨ RISC-V 64 平台完整支持
- ✨ 自动化安装脚本
- ✨ 完整的文档和检查清单

**修复**:
- 🐛 TUI 版本匹配问题
- 🐛 OAuth 导入路径错误
- 🐛 Rolldown binding 缺失

**优化**:
- ⚡ 构建时间优化（约 45 秒）
- ⚡ 跳过不必要的原生模块编译

## ⚖️ 许可证

MIT License

Copyright (c) 2026 OpenClaw

详见: https://github.com/openclaw/openclaw/blob/main/LICENSE

---

**维护者**: OpenClaw Community
**RISC-V 移植**: 基于 Bianbu Linux RISC-V 64 测试
**打包工具**: npm 10.9.2, pnpm 10.23.0, Node.js 22.22.0
