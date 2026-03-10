# OpenClaw RISC-V 安装验证清单

## 安装前检查 ✓

- [ ] 系统架构为 RISC-V 64
  ```bash
  uname -m  # 应显示 riscv64
  ```

- [ ] Node.js 版本 >= 22.0.0
  ```bash
  node -v
  ```

- [ ] 可用磁盘空间 >= 500MB
  ```bash
  df -h .
  ```

- [ ] 可用内存 >= 2GB (推荐 4GB+)
  ```bash
  free -h
  ```

## 安装步骤验证 ✓

- [ ] 下载并解压安装包
  ```bash
  ls -lh openclaw-2026.3.9-riscv64.tgz patch-rolldown-binding.mjs install-riscv64.sh
  ```

- [ ] 运行安装脚本
  ```bash
  chmod +x install-riscv64.sh
  ./install-riscv64.sh
  ```

- [ ] 选择安装方式（全局/本地/用户目录）

- [ ] 等待安装完成

- [ ] 应用 RISC-V 补丁
  ```bash
  node patch-rolldown-binding.mjs
  ```

## 安装后验证 ✓

### 1. 命令可用性

- [ ] 检查 openclaw 命令
  ```bash
  # 全局安装
  openclaw --version

  # 本地安装
  ./openclaw-local/node_modules/.bin/openclaw --version

  # 用户目录安装
  ~/.local/bin/openclaw --version
  ```

- [ ] 预期输出: `🦞 OpenClaw 2026.3.9-riscv64 (74890a5)`

### 2. Rolldown Binding

- [ ] 检查 rolldown binding 是否存在
  ```bash
  # 全局安装
  ls $(npm root -g)/openclaw/node_modules/@rolldown/binding-linux-riscv64-gnu/

  # 本地安装
  ls ./openclaw-local/node_modules/@rolldown/binding-linux-riscv64-gnu/
  ```

- [ ] 预期: 包含 `index.js` 和 `.node` 文件

### 3. 依赖版本

- [ ] 检查 pi-tui 版本
  ```bash
  # 全局安装示例
  cd $(npm root -g)/openclaw
  npm list @mariozechner/pi-tui
  ```

- [ ] 预期版本: `0.57.1`

### 4. 配置初始化

- [ ] 运行配置向导
  ```bash
  openclaw onboard
  ```

- [ ] 完成以下配置:
  - [ ] 选择 AI 提供商
  - [ ] 输入 API 密钥
  - [ ] 配置网关设置
  - [ ] (可选) 配置频道

- [ ] 验证配置文件已创建
  ```bash
  cat ~/.openclaw/openclaw.json
  ```

### 5. 网关测试

- [ ] 启动网关（前台）
  ```bash
  openclaw gateway run --bind loopback --port 18789
  ```

- [ ] 在另一个终端检查端口监听
  ```bash
  ss -ltnp | grep 18789
  ```

- [ ] 预期输出: 显示端口 18789 正在监听

- [ ] 检查网关状态
  ```bash
  openclaw gateway status
  ```

- [ ] 停止网关 (Ctrl+C)

### 6. Agent 功能测试

- [ ] 测试简单对话
  ```bash
  openclaw agent --message "你好"
  ```

- [ ] 预期: 收到 AI 回复

- [ ] 测试会话管理
  ```bash
  openclaw agent --session-id test-session --message "记住这个数字：42"
  openclaw agent --session-id test-session --message "我刚才说的数字是多少？"
  ```

- [ ] 预期: AI 能记住会话中的信息

### 7. TUI 测试

- [ ] 启动 TUI
  ```bash
  openclaw tui
  ```

- [ ] 验证 TUI 功能:
  - [ ] 界面正常显示
  - [ ] 可以输入消息
  - [ ] 可以接收回复
  - [ ] 可以滚动查看历史
  - [ ] 可以退出 (Ctrl+C)

### 8. 频道状态

- [ ] 检查频道状态
  ```bash
  openclaw channels status
  ```

- [ ] 预期: 显示配置的频道列表（可能为空）

## 常见问题快速检查 ✓

### 问题: 命令未找到

- [ ] 检查 PATH 配置
  ```bash
  echo $PATH
  npm config get prefix  # 全局安装
  ```

- [ ] 添加到 PATH (如需要)
  ```bash
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
  source ~/.bashrc
  ```

### 问题: Rolldown binding 错误

- [ ] 重新运行补丁
  ```bash
  cd <安装目录>/node_modules/openclaw
  node <包目录>/patch-rolldown-binding.mjs
  ```

- [ ] 验证下载成功
  ```bash
  ls node_modules/@rolldown/binding-linux-riscv64-gnu/
  ```

### 问题: 网关连接失败

- [ ] 检查网关进程
  ```bash
  ps aux | grep "openclaw.*gateway"
  ```

- [ ] 检查端口占用
  ```bash
  ss -ltnp | grep 18789
  ```

- [ ] 查看网关日志
  ```bash
  tail -100 ~/.openclaw/logs/gateway.log
  ```

### 问题: 内存不足

- [ ] 设置内存限制
  ```bash
  export NODE_OPTIONS="--max-old-space-size=4096"
  ```

- [ ] 检查当前内存使用
  ```bash
  free -h
  top -b -n 1 | grep openclaw
  ```

## 性能基准测试 ✓

### 1. 启动时间

- [ ] 测试命令启动时间
  ```bash
  time openclaw --version
  ```

- [ ] 预期: < 2 秒

### 2. 对话响应时间

- [ ] 测试简单对话
  ```bash
  time openclaw agent --message "1+1等于几？"
  ```

- [ ] 记录响应时间: ______ 秒
- [ ] 取决于网络和 AI 提供商

### 3. 内存使用

- [ ] 运行网关并检查内存
  ```bash
  openclaw gateway run &
  sleep 5
  ps aux | grep "openclaw.*gateway" | awk '{print $6}'
  ```

- [ ] 记录内存使用: ______ KB
- [ ] 预期: 通常 100-500 MB

## 完整性检查清单 ✓

- [ ] ✅ OpenClaw 安装成功
- [ ] ✅ RISC-V 补丁已应用
- [ ] ✅ 配置文件已创建
- [ ] ✅ 网关可以启动
- [ ] ✅ Agent 功能正常
- [ ] ✅ TUI 可以使用
- [ ] ✅ 频道状态可查询
- [ ] ✅ 日志正常记录

## 下一步 📋

安装验证完成后:

1. **配置自动启动** (可选)
   ```bash
   # 创建 systemd 服务
   # 参见 GATEWAY_RUN_GUIDE.md
   ```

2. **安装插件** (可选)
   ```bash
   openclaw plugins install <plugin-name>
   ```

3. **配置频道** (可选)
   ```bash
   openclaw channels add telegram
   openclaw channels add discord
   ```

4. **备份配置**
   ```bash
   cp ~/.openclaw/openclaw.json ~/.openclaw/openclaw.json.backup
   ```

5. **查阅文档**
   - README.md - 完整说明
   - riscv64-porting-notes.md - RISC-V 技术细节
   - https://docs.openclaw.ai/ - 官方文档

---

**完成日期**: ____________

**验证人**: ____________

**备注**: ____________
