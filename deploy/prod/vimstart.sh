#!/bin/bash
set -e

echo "🔍 检测 Linux 发行版..."

if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "❌ 无法检测系统类型，请手动安装 NeoVim。"
    exit 1
fi

echo "系统检测结果: $OS"

case "$OS" in
    ubuntu|debian)
        echo "📦 使用 apt 安装 NeoVim..."
        sudo apt update
        sudo apt install neovim -y
        ;;
    centos|rhel)
        echo "📦 使用 yum 安装 NeoVim..."
        sudo yum install epel-release -y
        sudo yum install neovim -y
        ;;
    fedora)
        echo "📦 使用 dnf 安装 NeoVim..."
        sudo dnf install neovim -y
        ;;
    arch)
        echo "📦 使用 pacman 安装 NeoVim..."
        sudo pacman -Sy --noconfirm neovim
        ;;
    *)
        echo "⚠️ 未知系统，使用 AppImage 安装 NeoVim..."
        wget https://github.com/neovim/neovim/releases/latest/download/nvim.appimage -O nvim
        chmod u+x nvim
        sudo mv nvim /usr/local/bin/nvim
        ;;
esac

echo "✅ 安装完成，版本信息："
nvim --version | head -n 3

