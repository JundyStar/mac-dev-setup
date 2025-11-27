#!/bin/bash

# Mac 开发环境安装脚本
# 此脚本会自动安装和配置所有开发环境

set -e  # 遇到错误时退出

echo "=========================================="
echo "Mac 开发环境安装脚本"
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

# 1. 检查并安装 Xcode Command Line Tools
echo "【步骤 1/9】检查 Xcode Command Line Tools..."
if xcode-select -p &> /dev/null; then
    echo "✅ Xcode Command Line Tools 已安装"
else
    echo "⚠️  Xcode Command Line Tools 未安装，开始安装..."
    xcode-select --install
    echo "请在弹出的对话框中点击'安装'，安装完成后按 Enter 继续..."
    read
fi
echo ""

# 2. 安装 Homebrew
echo "【步骤 2/9】安装 Homebrew..."
if command -v brew &> /dev/null; then
    echo "✅ Homebrew 已安装"
    brew --version
elif [ -f "$BREW_PATH/bin/brew" ]; then
    echo "⚠️  Homebrew 已安装但未在 PATH 中，正在配置..."
    eval "$($BREW_PATH/bin/brew shellenv)"
    echo 'eval "$('"$BREW_PATH"'/bin/brew shellenv)"' >> ~/.zprofile
    echo "✅ Homebrew 配置完成"
else
    echo "🔧 配置 Git 使用 HTTP/1.1（解决 HTTP2 错误）..."
    git config --global http.version HTTP/1.1
    echo "✅ Git 已配置为使用 HTTP/1.1"
    echo ""
    
    echo "📦 开始安装 Homebrew（需要输入管理员密码）..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # 配置 Homebrew 到 PATH
    echo "配置 Homebrew 环境变量..."
    if [ "$ARCH" = "arm64" ]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/usr/local/bin/brew shellenv)"
    fi
    echo "✅ Homebrew 安装完成"
fi

# 验证 Homebrew
brew --version
brew update
echo ""

# 3. 安装/升级 Git
echo "【步骤 3/9】安装/升级 Git..."
CURRENT_GIT_VERSION=$(git --version 2>/dev/null || echo "")
if command -v brew &> /dev/null && ! brew list git &> /dev/null; then
    echo "📦 通过 Homebrew 安装 Git..."
    brew install git
    source ~/.zprofile
else
    echo "✅ Git 已安装"
fi
git --version
echo ""

# 4. 配置 SSH 密钥（用于 GitHub）
echo "【步骤 4/9】配置 SSH 密钥（用于 GitHub）..."
SSH_KEY_NEWLY_GENERATED=false
if [ -f ~/.ssh/id_ed25519 ] || [ -f ~/.ssh/id_rsa ]; then
    echo "✅ SSH 密钥已存在"
    if [ -f ~/.ssh/id_ed25519.pub ]; then
        echo "公钥文件: ~/.ssh/id_ed25519.pub"
    elif [ -f ~/.ssh/id_rsa.pub ]; then
        echo "公钥文件: ~/.ssh/id_rsa.pub"
    fi
else
    echo "📦 生成新的 SSH 密钥..."
    SSH_KEY_NEWLY_GENERATED=true
    
    # 获取 Git 邮箱（如果已配置）
    GIT_EMAIL=$(git config --global user.email 2>/dev/null || echo "")
    if [ -z "$GIT_EMAIL" ]; then
        echo "⚠️  未检测到 Git 邮箱配置，使用默认邮箱"
        GIT_EMAIL="$(whoami)@$(hostname)"
    fi
    
    # 生成 ed25519 密钥（推荐）
    ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f ~/.ssh/id_ed25519 -N "" <<< "y" 2>&1 | grep -v "^Generating"
    
    if [ $? -eq 0 ] || [ -f ~/.ssh/id_ed25519 ]; then
        echo "✅ SSH 密钥生成成功"
    else
        echo "⚠️  SSH 密钥生成可能已存在或失败，继续..."
        SSH_KEY_NEWLY_GENERATED=false
    fi
fi

# 确保 .ssh 目录权限正确
if [ -d ~/.ssh ]; then
    chmod 700 ~/.ssh
    chmod 600 ~/.ssh/id_* 2>/dev/null || true
    chmod 644 ~/.ssh/*.pub 2>/dev/null || true
fi

# 启动 SSH agent 并添加密钥
echo "配置 SSH agent..."
eval "$(ssh-agent -s)" > /dev/null 2>&1
if [ -f ~/.ssh/id_ed25519 ]; then
    ssh-add ~/.ssh/id_ed25519 2>/dev/null || true
elif [ -f ~/.ssh/id_rsa ]; then
    ssh-add ~/.ssh/id_rsa 2>/dev/null || true
fi

# 显示公钥
echo ""
echo "📋 您的 SSH 公钥内容："
if [ -f ~/.ssh/id_ed25519.pub ]; then
    cat ~/.ssh/id_ed25519.pub
    pbcopy < ~/.ssh/id_ed25519.pub 2>/dev/null && echo "✅ 公钥已复制到剪贴板" || true
elif [ -f ~/.ssh/id_rsa.pub ]; then
    cat ~/.ssh/id_rsa.pub
    pbcopy < ~/.ssh/id_rsa.pub 2>/dev/null && echo "✅ 公钥已复制到剪贴板" || true
fi

echo ""
if [ "$SSH_KEY_NEWLY_GENERATED" = true ]; then
    echo "⚠️  下一步：将上面的公钥添加到 GitHub"
    echo "   1. 访问: https://github.com/settings/keys"
    echo "   2. 点击 'New SSH key'"
    echo "   3. 粘贴上面的公钥内容"
    echo "   4. 点击 'Add SSH key'"
    echo "   完成后可以运行 'ssh -T git@github.com' 测试连接"
else
    echo "🔍 测试 GitHub SSH 连接..."
    
    # 确保密钥已添加到 SSH agent
    if ! ssh-add -l >/dev/null 2>&1; then
        eval "$(ssh-agent -s)" >/dev/null 2>&1
    fi
    
    # 获取当前已加载的密钥列表
    SSH_IDENTITIES=$(ssh-add -l 2>/dev/null || true)
    
    # 添加密钥到 agent（如果还没有）
    if [ -f ~/.ssh/id_ed25519 ] && ! echo "$SSH_IDENTITIES" | grep -q "id_ed25519"; then
        ssh-add ~/.ssh/id_ed25519 2>/dev/null || true
        SSH_IDENTITIES=$(ssh-add -l 2>/dev/null || true)
    elif [ -f ~/.ssh/id_rsa ] && ! echo "$SSH_IDENTITIES" | grep -q "id_rsa"; then
        ssh-add ~/.ssh/id_rsa 2>/dev/null || true
        SSH_IDENTITIES=$(ssh-add -l 2>/dev/null || true)
    fi
    
    # ssh -T 在成功认证时也会返回 1，需要暂时关闭 set -e 避免脚本退出
    set +e
    SSH_TEST_OUTPUT=$(ssh -T git@github.com 2>&1)
    SSH_TEST_EXIT_CODE=$?
    set -e
    
    # GitHub 成功认证会返回 exit code 1，但输出中包含 "successfully authenticated"
    if echo "$SSH_TEST_OUTPUT" | grep -qi "successfully authenticated"; then
        echo "✅ GitHub SSH 连接测试成功！"
        echo "   $SSH_TEST_OUTPUT" | grep -i "successfully authenticated" | head -1
        echo ""
        echo "💡 提示: 'does not provide shell access' 是正常消息，表示 GitHub 不提供 shell 访问"
        echo "   但这不影响使用 SSH 进行 Git 操作（clone, push, pull 等）"
    elif echo "$SSH_TEST_OUTPUT" | grep -qi "permission denied"; then
        echo "❌ GitHub SSH 连接测试失败: Permission denied (publickey)"
        echo ""
        echo "🔧 排查步骤："
        echo "   1. 确认公钥已添加到 GitHub: https://github.com/settings/keys"
        echo "   2. 检查密钥指纹是否匹配:"
        ssh-add -l -E sha256 2>/dev/null || echo "      没有找到加载的密钥"
        echo "   3. 查看详细调试信息: ssh -vT git@github.com"
        echo ""
        echo "   详细说明: https://docs.github.com/en/authentication/troubleshooting-ssh/error-permission-denied-publickey"
    else
        echo "⚠️  GitHub SSH 连接测试异常"
        echo "   输出: $SSH_TEST_OUTPUT"
        echo "   退出码: $SSH_TEST_EXIT_CODE"
        echo ""
        echo "   请手动测试: ssh -T git@github.com"
        echo "   或查看详细调试: ssh -vT git@github.com"
    fi
fi
echo ""

# 5. 安装 Node.js & npm
echo "【步骤 5/9】安装 Node.js & npm..."
if command -v node &> /dev/null; then
    echo "✅ Node.js 已安装"
    node --version
    npm --version
else
    echo "📦 安装 Node.js LTS 版本..."
    if command -v brew &> /dev/null; then
        brew install node@20
        brew link --overwrite node@20
        source ~/.zprofile
    else
        echo "❌ Homebrew 未安装，无法安装 Node.js"
        exit 1
    fi
    echo "✅ Node.js 安装完成"
    node --version
    npm --version
    
    # 配置 npm 镜像（可选，使用淘宝镜像加速）
    echo "配置 npm 镜像源（淘宝镜像）..."
    npm config set registry https://registry.npmmirror.com
    echo "✅ npm 镜像配置完成"
fi
echo ""

# 6. 安装 Python
echo "【步骤 6/9】安装 Python..."
if command -v python3 &> /dev/null; then
    echo "✅ Python 已安装"
    python3 --version
    python3 -m pip --version 2>/dev/null || true
else
    echo "📦 安装 Python 3..."
    if command -v brew &> /dev/null; then
        brew install python@3.12
        brew link --overwrite --force python@3.12 || true
        source ~/.zprofile
        
        echo "✅ Python 安装完成"
        python3 --version
        python3 -m ensurepip --upgrade 2>/dev/null || true
        python3 -m pip --version 2>/dev/null || true
        
        # 配置 pip 镜像（可选，加速下载）
        echo "配置 pip 镜像源（可选）..."
        python3 -m pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple || true
        echo "✅ pip 镜像配置完成（如需恢复可运行: python3 -m pip config unset global.index-url）"
    else
        echo "❌ Homebrew 未安装，无法安装 Python"
        exit 1
    fi
fi
echo ""

# 7. 安装 Java (OpenJDK)
echo "【步骤 7/9】安装 Java (OpenJDK)..."
if command -v java &> /dev/null && java -version &> /dev/null 2>&1; then
    echo "✅ Java 已安装"
    java -version 2>&1 | head -n 1
else
    echo "📦 安装 OpenJDK 21（LTS 版本）..."
    if command -v brew &> /dev/null; then
        brew install openjdk@21
        
        # 配置 Java 环境变量
        echo "配置 Java 环境变量..."
        if [ "$ARCH" = "arm64" ]; then
            sudo ln -sfn /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-21.jdk
            echo 'export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"' >> ~/.zprofile
            echo 'export JAVA_HOME="/opt/homebrew/opt/openjdk@21"' >> ~/.zprofile
        else
            sudo ln -sfn /usr/local/opt/openjdk@21/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-21.jdk
            echo 'export PATH="/usr/local/opt/openjdk@21/bin:$PATH"' >> ~/.zprofile
            echo 'export JAVA_HOME="/usr/local/opt/openjdk@21"' >> ~/.zprofile
        fi
        source ~/.zprofile
        echo "✅ Java 安装完成"
        java -version 2>&1 | head -n 1
    else
        echo "❌ Homebrew 未安装，无法安装 Java"
        exit 1
    fi
fi
echo ""

# 8. 安装 Go
echo "【步骤 8/9】安装 Go..."
if command -v go &> /dev/null; then
    echo "✅ Go 已安装"
    go version
else
    echo "📦 安装 Go..."
    if command -v brew &> /dev/null; then
        brew install go
        source ~/.zprofile
        
        # 配置 Go 环境变量（可选）
        if ! grep -q "GOPATH" ~/.zprofile; then
            echo 'export GOPATH="$HOME/go"' >> ~/.zprofile
            echo 'export PATH="$GOPATH/bin:$PATH"' >> ~/.zprofile
        fi
        source ~/.zprofile
        
        # 配置 Go 代理（国内加速）
        echo "配置 Go 代理（七牛云镜像）..."
        go env -w GOPROXY=https://goproxy.cn,direct
        
        echo "✅ Go 安装完成"
        go version
    else
        echo "❌ Homebrew 未安装，无法安装 Go"
        exit 1
    fi
fi
echo ""

# 9. 验证 Docker
echo "【步骤 9/9】检查 Docker..."
if command -v docker &> /dev/null; then
    echo "✅ Docker 已安装"
    docker --version
    docker compose version
else
    echo "⚠️  Docker 未安装，请手动安装 Docker Desktop for Mac"
    echo "   下载地址: https://www.docker.com/products/docker-desktop"
fi
echo ""

# 总结
echo "=========================================="
echo "✅ 安装完成！"
echo "=========================================="
echo ""
echo "已安装的工具："
echo "- Xcode Command Line Tools: ✅"
echo "- Homebrew: $(brew --version 2>/dev/null | head -n 1 || echo '❌')"
echo "- Git: $(git --version 2>/dev/null || echo '❌')"
echo "- SSH 密钥: $(if [ -f ~/.ssh/id_ed25519.pub ] || [ -f ~/.ssh/id_rsa.pub ]; then echo '✅'; else echo '❌'; fi)"
echo "- Node.js: $(node --version 2>/dev/null || echo '❌')"
echo "- npm: $(npm --version 2>/dev/null || echo '❌')"
echo "- Python: $(python3 --version 2>/dev/null | head -n 1 || echo '❌')"
echo "- Java: $(java -version 2>&1 | head -n 1 || echo '❌')"
echo "- Go: $(go version 2>/dev/null || echo '❌')"
echo "- Docker: $(docker --version 2>/dev/null || echo '❌')"
echo ""
echo "⚠️  重要提示："
echo "   1. 请重新打开终端或运行: source ~/.zprofile"
echo "   2. 环境变量已配置到 ~/.zprofile"
echo "   3. 如需配置 Git 用户信息，请运行:"
echo "      git config --global user.name \"Your Name\""
echo "      git config --global user.email \"your.email@example.com\""
echo "   4. SSH 公钥已显示在上方，请添加到 GitHub:"
echo "      https://github.com/settings/keys"
echo "   5. 测试 GitHub SSH 连接: ssh -T git@github.com"
echo ""
echo "=========================================="

