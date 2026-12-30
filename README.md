# laowang-nvim

老王的 Neovim 配置，基于 [NvChad/starter](https://github.com/NvChad/starter)（NvChad v2.5）。

## 特性

- NvChad v2.5 + onedark 主题
- [term-mgr.nvim](https://github.com/wzxzhuxi/term-mgr.nvim)：多终端管理器，`<leader>h` 切换
- `lua/start_page.lua`：无文件启动时的动画欢迎页
- conform.nvim（Lua 使用 stylua）、nvim-lspconfig（启用 lua_ls、html、cssls）
- 自定义映射：`;` 进入命令模式、`jk` 退出插入模式、`<leader>e` 开关 NvimTree

## 环境要求

- Neovim >= 0.11
- git
- C 编译器（gcc/clang）和 make（treesitter 编译解析器用）
- 推荐：Nerd Font、ripgrep、fd

## 一键安装

在新电脑上执行：

```bash
git clone https://github.com/wzxzhuxi/laowang-nvim.git ~/.config/nvim
```

或者用安装脚本（已有 `~/.config/nvim` 时会先备份到 `~/.config/nvim.bak.<时间>`）：

```bash
curl -fsSL https://raw.githubusercontent.com/wzxzhuxi/laowang-nvim/main/install.sh | bash
```

首次打开 `nvim` 时 lazy.nvim 会自动安装缺失的插件；LSP 服务器可在 nvim 中通过 `:Mason` 安装。

## 更新与同步

- 更新插件（含 NvChad 核心）：在 nvim 中执行 `:Lazy update`
- 更新配置本身：在本目录执行 `git pull`
- 依赖版本由 `lazy-lock.json` 锁定，多台电脑间保持一致

## 结构

- `init.lua`：启动入口，自动引导 lazy.nvim 并加载 NvChad
- `lua/chadrc.lua`：NvChad 配置（主题等）
- `lua/mappings.lua`：快捷键
- `lua/plugins/init.lua`：插件列表
- `lua/configs/`：lazy / conform / lspconfig 配置
- `lua/start_page.lua`：启动欢迎页
- `install.sh`：一键安装脚本
