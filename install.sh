#!/usr/bin/env bash
set -euo pipefail

REPO="https://github.com/wzxzhuxi/laowang-nvim.git"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

if ! command -v nvim >/dev/null 2>&1; then
  echo "未找到 nvim，请先安装 Neovim >= 0.11" >&2
  exit 1
fi

if [ -e "$CONFIG_DIR" ]; then
  backup="${CONFIG_DIR}.bak.$(date +%Y%m%d%H%M%S)"
  mv "$CONFIG_DIR" "$backup"
  echo "已备份原配置到 $backup"
fi

git clone "$REPO" "$CONFIG_DIR"

if nvim --headless "+Lazy! install" +qa >/dev/null 2>&1; then
  echo "插件安装完成"
else
  echo "插件自动安装未完全成功，首次打开 nvim 时会继续安装" >&2
fi

echo "安装完成，运行 nvim 即可使用"
