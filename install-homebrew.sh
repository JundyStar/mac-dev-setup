#!/bin/bash

# Homebrew 安装脚本
# 此脚本会安装 Homebrew 并配置环境变量

echo "=========================================="
echo "Homebrew 安装脚本"
echo "=========================================="
echo ""

# 检测系统架构
ARCH=$(uname -m)
if [ "$ARCH" = "arm64" ]; then
    BREW_PATH="/opt/homebrew"
    echo "✅ 检测到 Apple Silicon (arm64) Mac"
else
    BREW_PATH="/usr/local"
    echo "✅ 检测到 Intel Mac"
fi
echo ""

# 检查是否已安装
if command -v brew &> /dev/null; then
    echo "✅ Homebrew 已安装"
    brew --version
    exit 0
elif [ -f "$BREW_PATH/bin/brew" ]; then
    echo "⚠️  Homebrew 已安装但未在 PATH 中，正在配置..."
    eval "$($BREW_PATH/bin/brew shellenv)"
    if [ "$ARCH" = "arm64" ]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    else
        echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
    fi
    echo "✅ Homebrew 配置完成"
    brew --version
    exit 0
fi

# 开始安装
echo "📦 开始安装 Homebrew..."
echo "⚠️  此过程需要输入管理员密码，请在弹出的窗口中输入密码"
echo ""

/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 安装完成后配置环境变量
echo ""
echo "配置 Homebrew 环境变量..."

if [ "$ARCH" = "arm64" ]; then
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv)"
else
    echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/usr/local/bin/brew shellenv)"
fi

echo "✅ Homebrew 安装完成"
echo ""
echo "验证安装:"
brew --version
echo ""
echo "更新 Homebrew:"
brew update
echo ""
echo "=========================================="
echo "✅ 安装完成！"
echo "=========================================="
echo ""
echo "下一步："
echo "1. 重新加载配置: source ~/.zprofile"
echo "2. 告诉我继续，我会安装其他工具"
echo ""

