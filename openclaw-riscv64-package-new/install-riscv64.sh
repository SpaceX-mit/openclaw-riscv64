#!/bin/bash
# OpenClaw RISC-V 64 安装脚本
# 版本: 2026.3.9-riscv64
# 平台: Linux RISC-V 64

set -e

echo "========================================="
echo "OpenClaw RISC-V 64 安装脚本"
echo "版本: 2026.3.9-riscv64"
echo "========================================="
echo

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查系统架构
check_architecture() {
    ARCH=$(uname -m)
    if [ "$ARCH" != "riscv64" ]; then
        echo -e "${YELLOW}警告: 当前架构是 $ARCH，不是 riscv64${NC}"
        echo -e "${YELLOW}此安装包专为 RISC-V 64 平台优化${NC}"
        read -p "是否继续安装? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        echo -e "${GREEN}✓ 检测到 RISC-V 64 架构${NC}"
    fi
}

# 检查 Node.js
check_nodejs() {
    if ! command -v node &> /dev/null; then
        echo -e "${RED}✗ 未找到 Node.js${NC}"
        echo "请先安装 Node.js 22 或更高版本"
        echo "推荐使用: https://nodejs.org/"
        exit 1
    fi

    NODE_VERSION=$(node -v | sed 's/v//' | cut -d. -f1)
    if [ "$NODE_VERSION" -lt 22 ]; then
        echo -e "${RED}✗ Node.js 版本过低 (当前: $(node -v))${NC}"
        echo "需要 Node.js 22 或更高版本"
        exit 1
    fi

    echo -e "${GREEN}✓ Node.js $(node -v)${NC}"
}

# 检查 pnpm
check_pnpm() {
    if ! command -v pnpm &> /dev/null; then
        echo -e "${YELLOW}⚠ 未找到 pnpm，将使用 npm 安装${NC}"
        USE_PNPM=false
    else
        echo -e "${GREEN}✓ pnpm $(pnpm -v)${NC}"
        USE_PNPM=true
    fi
}

# 安装方式选择
select_install_method() {
    echo
    echo "请选择安装方式:"
    echo "  1) 全局安装 (推荐，需要 sudo)"
    echo "  2) 本地安装 (安装到当前目录)"
    echo "  3) 用户目录安装 (~/.openclaw)"
    echo
    read -p "请选择 (1-3): " INSTALL_METHOD

    case $INSTALL_METHOD in
        1)
            INSTALL_TYPE="global"
            echo -e "${GREEN}选择: 全局安装${NC}"
            ;;
        2)
            INSTALL_TYPE="local"
            echo -e "${GREEN}选择: 本地安装${NC}"
            ;;
        3)
            INSTALL_TYPE="user"
            echo -e "${GREEN}选择: 用户目录安装${NC}"
            ;;
        *)
            echo -e "${RED}无效选择，默认使用本地安装${NC}"
            INSTALL_TYPE="local"
            ;;
    esac
}

# 全局安装
install_global() {
    echo
    echo "开始全局安装..."

    if [ "$USE_PNPM" = true ]; then
        sudo pnpm add -g openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    else
        sudo npm install -g openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    fi

    INSTALL_DIR=$(npm root -g)/openclaw
    echo -e "${GREEN}✓ 全局安装完成${NC}"
}

# 本地安装
install_local() {
    echo
    echo "开始本地安装..."

    mkdir -p openclaw-local
    cd openclaw-local

    if [ "$USE_PNPM" = true ]; then
        pnpm init -y > /dev/null 2>&1
        pnpm add ../openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    else
        npm init -y > /dev/null 2>&1
        npm install ../openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    fi

    INSTALL_DIR="$(pwd)/node_modules/openclaw"
    cd ..
    echo -e "${GREEN}✓ 本地安装完成${NC}"
    echo -e "${YELLOW}安装位置: ./openclaw-local${NC}"
}

# 用户目录安装
install_user() {
    echo
    echo "开始用户目录安装..."

    INSTALL_DIR="$HOME/.openclaw/installation"
    mkdir -p "$INSTALL_DIR"
    cd "$INSTALL_DIR"

    if [ "$USE_PNPM" = true ]; then
        pnpm init -y > /dev/null 2>&1
        pnpm add $(dirname $(dirname $(realpath $0)))/openclaw-riscv64-package-new/openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    else
        npm init -y > /dev/null 2>&1
        npm install $(dirname $(dirname $(realpath $0)))/openclaw-riscv64-package-new/openclaw-2026.3.9-riscv64.tgz --ignore-scripts
    fi

    INSTALL_DIR="$INSTALL_DIR/node_modules/openclaw"

    # 创建符号链接
    mkdir -p "$HOME/.local/bin"
    ln -sf "$INSTALL_DIR/openclaw.mjs" "$HOME/.local/bin/openclaw"

    echo -e "${GREEN}✓ 用户目录安装完成${NC}"
    echo -e "${YELLOW}安装位置: $INSTALL_DIR${NC}"
    echo -e "${YELLOW}确保 ~/.local/bin 在您的 PATH 中${NC}"
}

# 应用 RISC-V 补丁
apply_riscv_patch() {
    echo
    echo "应用 RISC-V 平台补丁..."

    cd "$INSTALL_DIR"

    # 应用 rolldown binding 补丁
    SCRIPT_DIR=$(dirname $(realpath $0))
    if [ -f "$SCRIPT_DIR/patch-rolldown-binding.mjs" ]; then
        node "$SCRIPT_DIR/patch-rolldown-binding.mjs"
        echo -e "${GREEN}✓ rolldown RISC-V binding 已安装${NC}"
    else
        echo -e "${RED}✗ 找不到 patch-rolldown-binding.mjs${NC}"
        echo -e "${YELLOW}请手动运行补丁脚本${NC}"
    fi
}

# 验证安装
verify_installation() {
    echo
    echo "验证安装..."

    if [ "$INSTALL_TYPE" = "global" ]; then
        if openclaw --version > /dev/null 2>&1; then
            echo -e "${GREEN}✓ OpenClaw 全局命令可用${NC}"
            openclaw --version
        else
            echo -e "${RED}✗ OpenClaw 命令不可用${NC}"
        fi
    elif [ "$INSTALL_TYPE" = "user" ]; then
        if [ -x "$HOME/.local/bin/openclaw" ]; then
            echo -e "${GREEN}✓ OpenClaw 用户命令已创建${NC}"
            "$HOME/.local/bin/openclaw" --version
        else
            echo -e "${YELLOW}⚠ 请确保 ~/.local/bin 在您的 PATH 中${NC}"
        fi
    else
        if [ -x "./openclaw-local/node_modules/.bin/openclaw" ]; then
            echo -e "${GREEN}✓ OpenClaw 本地命令可用${NC}"
            ./openclaw-local/node_modules/.bin/openclaw --version
        else
            echo -e "${RED}✗ OpenClaw 命令不可用${NC}"
        fi
    fi
}

# 显示后续步骤
show_next_steps() {
    echo
    echo "========================================="
    echo "安装完成！"
    echo "========================================="
    echo
    echo "后续步骤:"
    echo

    if [ "$INSTALL_TYPE" = "global" ]; then
        echo "1. 运行配置向导:"
        echo "   openclaw onboard"
        echo
        echo "2. 启动网关:"
        echo "   openclaw gateway run --bind loopback --port 18789"
        echo
        echo "3. 测试 AI 对话:"
        echo "   openclaw agent --message '你好'"
    elif [ "$INSTALL_TYPE" = "user" ]; then
        echo "1. 确保 PATH 包含 ~/.local/bin:"
        echo "   echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc"
        echo "   source ~/.bashrc"
        echo
        echo "2. 运行配置向导:"
        echo "   openclaw onboard"
        echo
        echo "3. 启动网关:"
        echo "   openclaw gateway run --bind loopback --port 18789"
    else
        echo "1. 进入安装目录:"
        echo "   cd openclaw-local"
        echo
        echo "2. 运行配置向导:"
        echo "   ./node_modules/.bin/openclaw onboard"
        echo
        echo "3. 启动网关:"
        echo "   ./node_modules/.bin/openclaw gateway run --bind loopback --port 18789"
    fi

    echo
    echo "文档: https://docs.openclaw.ai/"
    echo "RISC-V 说明: riscv64-porting-notes.md"
    echo
}

# 主函数
main() {
    check_architecture
    check_nodejs
    check_pnpm
    select_install_method

    case $INSTALL_TYPE in
        global)
            install_global
            ;;
        local)
            install_local
            ;;
        user)
            install_user
            ;;
    esac

    apply_riscv_patch
    verify_installation
    show_next_steps
}

# 运行主函数
main
