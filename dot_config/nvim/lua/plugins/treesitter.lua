-- ============================================================
--  语法高亮  nvim-treesitter
--  支持语言: Python · C / C++ · Lua · Bash · JSON · YAML …
-- ============================================================

return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup({

        -- 自动安装的语言解析器
        ensure_installed = {
          "c", "cpp",        -- C / C++
          "python",          -- Python
          "lua",             -- Neovim 配置本身
          "bash",            -- Shell 脚本
          "json", "jsonc",   -- JSON
          "yaml",            -- YAML
          "toml",            -- TOML
          "markdown",        -- Markdown
          "vim", "vimdoc",   -- Vim 帮助文档
        },

        -- 遇到未安装的语言自动下载
        auto_install = true,

        -- ── 语法高亮 ──────────────────────────────────────────
        highlight = {
          enable = true,
          -- 禁用 Vim 内置的正则高亮（避免冲突）
          additional_vim_regex_highlighting = false,
        },

        -- ── 基于语法树的智能缩进 ──────────────────────────────
        indent = {
          enable = true,
        },

        -- ── 增量选择（按语法块扩大 / 缩小选区） ──────────────
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection    = "<C-space>", -- 开始选择
            node_incremental  = "<C-space>", -- 扩大到上层节点
            scope_incremental = "<C-s>",     -- 扩大到上层作用域
            node_decremental  = "<BS>",      -- 缩小到子节点
          },
        },

      })
    end,
  },
}
