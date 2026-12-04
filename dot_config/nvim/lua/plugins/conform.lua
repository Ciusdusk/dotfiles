-- ============================================================
--  conform.nvim：代码格式化
--  支持：Python (ruff/black)、C/C++ (clang-format)、JSON、Lua 等
-- ============================================================

return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },  -- 保存前触发
  cmd   = { "ConformInfo" },
  config = function()
    local conform = require("conform")

    conform.setup({
      -- ── 各语言对应的格式化工具 ──────────────────────────────
      -- 工具按顺序尝试，第一个可用的生效
      formatters_by_ft = {
        python     = { "ruff_format", "black" },   -- 优先 ruff，没有就用 black
        c          = { "clang_format" },
        cpp        = { "clang_format" },
        lua        = { "stylua" },
        json       = { "prettier" },
        markdown   = { "prettier" },
      },

      -- ── 保存时自动格式化 ────────────────────────────────────
      format_on_save = {
        timeout_ms = 1000,
        lsp_fallback = true,   -- 没有专用工具时降级到 LSP 格式化
      },
    })

    -- ── 手动格式化：<leader>f ───────────────────────────────
    -- 覆盖 lsp.lua 里的同名键位，优先走 conform
    vim.keymap.set({ "n", "v" }, "<leader>f", function()
      conform.format({
        async        = true,
        lsp_fallback = true,
      })
    end, { noremap = true, silent = true, desc = "格式化文件" })
  end,
}
