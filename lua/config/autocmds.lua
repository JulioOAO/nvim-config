vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local bufnr = args.buf
		vim.keymap.set("n", "<leader>la", vim.lsp.buf.code_action, { buffer = bufnr, desc = "LSP: code [a]ction" })
		vim.keymap.set("n", "<leader>ln", vim.lsp.buf.rename, { buffer = bufnr, desc = "LSP: re[n]ame" })
		vim.keymap.set(
			"n",
			"<leader>lt",
			vim.lsp.buf.type_definition,
			{ buffer = bufnr, desc = "LSP: [t]ype definition" }
		)
		vim.keymap.set(
			"n",
			"<leader>li",
			vim.lsp.buf.implementation,
			{ buffer = bufnr, desc = "LSP: [i]mplementation" }
		)
		vim.keymap.set("n", "<leader>lr", vim.lsp.buf.references, { buffer = bufnr, desc = "LSP: [r]eferences" })
	end,
})
