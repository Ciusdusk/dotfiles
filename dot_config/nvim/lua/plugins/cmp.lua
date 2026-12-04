-- ============================================================
--  补全配置  nvim-cmp
--  来源: LSP · 代码片段(LuaSnip) · 缓冲区 · 文件路径
-- ============================================================

return {
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",    -- LSP 补全源
      "hrsh7th/cmp-buffer",       -- 缓冲区单词补全
      "hrsh7th/cmp-path",         -- 文件路径补全
      "hrsh7th/cmp-cmdline",      -- 命令行补全
      "L3MON4D3/LuaSnip",         -- 代码片段引擎
      "saadparwaiz1/cmp_luasnip", -- LuaSnip 补全源
      "rafamadriz/friendly-snippets", -- 常用代码片段集合
    },
    config = function()
      local cmp     = require("cmp")
      local luasnip = require("luasnip")

      -- 加载 friendly-snippets
      require("luasnip.loaders.from_vscode").lazy_load()

      -- 补全菜单图标
      local kind_icons = {
        Text          = "󰉿", Method        = "󰆧", Function      = "󰊕",
        Constructor   = "",  Field         = "󰜢", Variable      = "󰀫",
        Class         = "󰠱", Interface     = "", Module        = "",
        Property      = "󰜢", Unit          = "󰑭", Value         = "󰎠",
        Enum          = "", Keyword       = "󰌋", Snippet       = "",
        Color         = "󰏘", File          = "󰈙", Reference     = "󰈇",
        Folder        = "󰉋", EnumMember    = "", Constant      = "󰏿",
        Struct        = "󰙅", Event         = "", Operator      = "󰆕",
        TypeParameter = "",
      }

      cmp.setup({
        -- 代码片段展开
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },

        -- 补全菜单边框
        window = {
          completion    = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered(),
        },

        -- 快捷键
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"]     = cmp.mapping.scroll_docs(-4),
          ["<C-f>"]     = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),         -- 手动触发补全
          ["<C-e>"]     = cmp.mapping.abort(),            -- 关闭补全
          ["<CR>"]      = cmp.mapping.confirm({
            behavior = cmp.ConfirmBehavior.Replace,
            select   = false,                             -- 只在已选中时确认
          }),
          -- Tab：选择下一项 / 跳转片段占位符
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          -- Shift-Tab：选择上一项 / 反向跳转片段
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),

        -- 补全来源（优先级从高到低）
        sources = cmp.config.sources({
          { name = "nvim_lsp", priority = 1000 },
          { name = "luasnip",  priority = 750  },
          { name = "buffer",   priority = 500  },
          { name = "path",     priority = 250  },
        }),

        -- 补全菜单格式
        formatting = {
          format = function(entry, vim_item)
            vim_item.kind = string.format("%s %s",
              kind_icons[vim_item.kind] or "?", vim_item.kind)
            vim_item.menu = ({
              nvim_lsp = "[LSP]",
              luasnip  = "[Snip]",
              buffer   = "[Buf]",
              path     = "[Path]",
            })[entry.source.name]
            return vim_item
          end,
        },
      })

      -- 命令行 / 搜索补全
      cmp.setup.cmdline({ "/", "?" }, {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })

      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources(
          { { name = "path" } },
          { { name = "cmdline" } }
        ),
      })
    end,
  },
}
