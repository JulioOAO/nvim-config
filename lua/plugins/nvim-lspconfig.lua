return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"Saghen/blink.cmp",
	},
	config = function()
		vim.lsp.config["luals"] = {
			cmd = { "lua-language-server" },
			filetypes = { "lua" },
			root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
			settings = {
				Lua = {
					runtime = {
						version = "LuaJIT",
					},
					diagnostics = {
						globals = { "vim" },
					},
					workspace = {
						checkThirdParty = false,
						library = {
							"${3rd}/luv/library",
							unpack(vim.api.nvim_get_runtime_file("", true)),
						},
					},
				},
			},
		}
		vim.lsp.config["ty"] = {
			settings = {
				ty = {
					diagnosticMode = "workspace",
					showSyntaxErrors = false,
				},
			},
		}
		vim.lsp.config("plantuml_lsp", {
			cmd = {
				"C:/Users/julio/go/bin/plantuml-lsp.exe",
				-- "--stdlib-path=/path/to/plantuml-stdlib",

				-- Elije opcionalmente una de estas dos opciones para diagnósticos:
				-- "--jar-path=/path/to/plantuml.jar",
				-- "--exec-path=plantuml",
			},
			filetypes = { "plantuml" },
			root_markers = { ".git" }, -- Equivalente moderno para la detección de la raíz del proyecto
			settings = {},
		})
		vim.lsp.enable({ "luals", "ty", "ruff", "postgres_lsp", "plantuml_lsp", "tsc" })
	end,
}
