-- ============================================================
--  LSP 配置  (nvim-lspconfig v3 + Neovim 0.11+ 原生 API)
--  语言服务器: pyright (Python) · clangd (C/C++)
-- ============================================================

return {

	-- ── 1. Mason：LSP 服务器包管理器 ──────────────────────────
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		config = function()
			require("mason").setup({
				ui = {
					border = "rounded",
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})
		end,
	},

	-- ── 2. Mason-lspconfig：自动安装语言服务器 ────────────────
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"pyright", -- Python
					"clangd", -- C / C++
				},
				automatic_installation = true,
			})
		end,
	},

	-- ── 3. nvim-lspconfig v3：使用新版原生 API ────────────────
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason-lspconfig.nvim",
			{ "j-hui/fidget.nvim", opts = {} }, -- LSP 加载进度提示
		},
		config = function()
			-- ── 诊断样式 ───────────────────────────────────────────
			vim.diagnostic.config({
				virtual_text = { prefix = "●" },
				signs = true,
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = { border = "rounded", source = true },
			})

			local signs = { Error = " ", Warn = " ", Hint = "󰌵 ", Info = " " }
			for type, icon in pairs(signs) do
				local hl = "DiagnosticSign" .. type
				vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
			end

			-- ── 全局 capabilities（接入 nvim-cmp 补全） ────────────
			local ok, cmp_lsp = pcall(require, "cmp_nvim_lsp")
			if ok then
				-- 新 API：用通配符 '*' 对所有服务器注入 capabilities
				vim.lsp.config("*", {
					capabilities = cmp_lsp.default_capabilities(),
				})
			end

			-- ── 快捷键：通过 LspAttach 自动绑定到 buffer ──────────
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspKeys", { clear = true }),
				callback = function(ev)
					local bufnr = ev.buf
					local map = function(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, {
							noremap = true,
							silent = true,
							buffer = bufnr,
							desc = desc,
						})
					end

					-- 跳转
					map("n", "gd", vim.lsp.buf.definition, "跳转到定义")
					map("n", "gD", vim.lsp.buf.declaration, "跳转到声明")
					map("n", "gr", vim.lsp.buf.references, "查找引用")
					map("n", "gi", vim.lsp.buf.implementation, "跳转到实现")
					map("n", "gt", vim.lsp.buf.type_definition, "跳转到类型定义")
					-- 文档
					map("n", "K", vim.lsp.buf.hover, "查看悬浮文档")
					map("n", "<C-k>", vim.lsp.buf.signature_help, "查看签名帮助")
					-- 重构
					map("n", "<leader>rn", vim.lsp.buf.rename, "重命名符号")
					map("n", "<leader>ca", vim.lsp.buf.code_action, "代码操作")
					map("n", "<leader>f", function()
						vim.lsp.buf.format({ async = true })
					end, "格式化文件")
					-- 诊断
					map("n", "[d", vim.diagnostic.goto_prev, "上一个诊断")
					map("n", "]d", vim.diagnostic.goto_next, "下一个诊断")
					map("n", "<leader>e", vim.diagnostic.open_float, "查看诊断详情")
					map("n", "<leader>dq", vim.diagnostic.setloclist, "诊断列表")
				end,
			})

			-- ── Python：pyright ────────────────────────────────────
			vim.lsp.config("pyright", {
				settings = {
					python = {
						analysis = {
							typeCheckingMode = "off", -- "off"/"basic"/"strict"
							autoSearchPaths = true,
							useLibraryCodeForTypes = true,
							diagnosticMode = "workspace",
						},
					},
				},
			})

			-- ── C / C++：clangd ────────────────────────────────────
			vim.lsp.config("clangd", {
				cmd = {
					"clangd",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders",
				},
				filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
			})

			-- 启用已配置的服务器
			vim.lsp.enable({ "pyright", "clangd" })
		end,
	},
}
