-- ============================================================
--  Neovim 配置入口  init.lua
--  插件管理器: lazy.nvim
-- ============================================================

-- 基础编辑选项
vim.opt.number = true -- 显示行号
vim.opt.relativenumber = false -- 相对行号
vim.opt.tabstop = 4 -- Tab 宽度
vim.opt.shiftwidth = 4 -- 缩进宽度
vim.opt.expandtab = true -- Tab 转空格
vim.opt.smartindent = true -- 智能缩进
vim.opt.wrap = true -- 视觉换行（长行折叠显示，不截断）
vim.opt.linebreak = true -- 在单词边界换行，而非字符中间
vim.opt.breakindent = true -- 折叠行保持原有缩进
vim.opt.termguicolors = true -- 开启真彩色
vim.opt.signcolumn = "yes" -- 始终显示符号列（避免抖动）
vim.opt.updatetime = 250 -- 更快的诊断刷新
vim.opt.mouse = "a" -- 允许鼠标

-- ① mapleader 必须最先设置，早于一切 keymap 定义
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ② 再禁用空格的默认行为（防止光标乱跑）
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })
vim.keymap.set("i", "jk", "<Esc>", { noremap = true, silent = true, desc = "退出插入模式" })
-- ============================================================
--  全局快捷键（任意文件都生效，用于验证 <leader> 是否正常）
-- ============================================================
local map = function(lhs, rhs, desc)
	vim.keymap.set("n", lhs, rhs, { noremap = true, silent = true, desc = desc })
end

-- 文件操作
map("<leader>w", "<cmd>w<cr>", "保存文件")
map("<leader>q", "<cmd>q<cr>", "关闭窗口")
map("<leader>Q", "<cmd>qa!<cr>", "强制退出")

-- 取消搜索高亮
map("<leader>nh", "<cmd>nohlsearch<cr>", "清除搜索高亮")

-- 视觉换行下的行移动（wrap = true 时 j/k 跳过折叠行，用 gj/gk 逐视觉行移动）
vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- 窗口导航（不需要插件）
map("<leader>wh", "<C-w>h", "移到左侧窗口")
map("<leader>wj", "<C-w>j", "移到下方窗口")
map("<leader>wk", "<C-w>k", "移到上方窗口")
map("<leader>wl", "<C-w>l", "移到右侧窗口")
map("<leader>ws", "<cmd>split<cr>", "水平分割")
map("<leader>wv", "<cmd>vsplit<cr>", "垂直分割")

-- Buffer 切换
map("<leader>bn", "<cmd>bnext<cr>", "下一个 buffer")
map("<leader>bp", "<cmd>bprevious<cr>", "上一个 buffer")
map("<leader>bd", "<cmd>bdelete<cr>", "关闭 buffer")

-- ============================================================
--  自动安装 lazy.nvim
-- ============================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- ============================================================
--  加载插件
-- ============================================================
require("lazy").setup("plugins", {
	change_detection = { notify = false },
})
