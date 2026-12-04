-- ============================================================
--  Telescope：模糊搜索 + MRU buffer 切换（类 VSCode Tab 切换）
-- ============================================================

return {
  "nvim-telescope/telescope.nvim",
  branch = "0.1.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    -- 可选：更快的 fzf 排序（需要 make）
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
      cond  = function() return vim.fn.executable("make") == 1 end,
    },
  },
  config = function()
    local telescope = require("telescope")
    local builtin   = require("telescope.builtin")
    local actions   = require("telescope.actions")

    telescope.setup({
      defaults = {
        prompt_prefix   = "  ",
        selection_caret = " ",
        border          = true,
        layout_strategy = "horizontal",
        layout_config   = { prompt_position = "top" },
        sorting_strategy = "ascending",
        mappings = {
          i = {
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<Esc>"] = actions.close,
          },
          n = {
            ["q"]     = actions.close,
            ["<Tab>"] = actions.move_selection_next,
            ["<S-Tab>"] = actions.move_selection_previous,
          },
        },
      },
      pickers = {
        -- buffer 列表默认按 MRU 排序
        buffers = {
          sort_mru             = true,
          ignore_current_buffer = true,
          initial_mode         = "normal",  -- 直接用方向键，不用打字
          mappings = {
            n = {
              ["d"] = actions.delete_buffer,  -- 在列表里按 d 关闭 buffer
            },
          },
        },
      },
    })

    -- 加载 fzf 扩展（如果编译成功）
    pcall(telescope.load_extension, "fzf")

    -- ── 快捷键 ────────────────────────────────────────────────
    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { noremap = true, silent = true, desc = desc })
    end

    -- 类 VSCode Ctrl+Tab：按 MRU 顺序弹出 buffer 列表
    map("<leader><Tab>", builtin.buffers,    "切换 Buffer（MRU）")
    map("<leader>bb",    builtin.buffers,    "切换 Buffer（MRU）")  -- 备用键位

    -- 常用搜索
    map("<leader>ff",    builtin.find_files, "查找文件")
    map("<leader>fg",    builtin.live_grep,  "全局搜索内容")
    map("<leader>fr",    builtin.oldfiles,   "最近打开的文件")
    map("<leader>fh",    builtin.help_tags,  "搜索帮助文档")
    map("<leader>/",     builtin.current_buffer_fuzzy_find, "当前文件内搜索")
  end,
}
