-- https://github.com/3BD-R/nvim/blob/041b8c018863c2460ca9e1e108f3bd8c376d73d0/lua/basic/term.lua
---@type integer|nil
local te_buf = nil

---@type integer|nil
local te_win_id = nil

local v = vim
local fun = v.fn
local api = v.api
local cmd = api.nvim_command

local gotoid = fun.win_gotoid
local getid = fun.win_getid

-- Configura el autocmd una sola vez fuera de la función
api.nvim_create_autocmd("TermOpen", {
	group = api.nvim_create_augroup("CustomTerminalSettings", { clear = true }),
	callback = function()
		v.opt_local.number = false
		v.opt_local.relativenumber = false
		v.opt_local.signcolumn = "no"
	end,
})

---@return string
local function get_target_dir()
	-- Si el buffer actual es de oil.nvim
	if v.bo.filetype == "oil" then
		local ok, oil = pcall(require, "oil")
		if ok then
			local oil_dir = oil.get_current_dir()
			if oil_dir and fun.isdirectory(oil_dir) == 1 then
				return oil_dir
			end
		end
	end

	-- Para archivos normales
	local buf_dir = fun.expand("%:p:h")
	if buf_dir ~= "" and fun.isdirectory(buf_dir) == 1 then
		return buf_dir
	end

	return fun.getcwd()
end

---@param dir string
local function sync_terminal_dir(dir)
	if not te_buf or fun.bufexists(te_buf) ~= 1 then
		return
	end

	-- Obtiene el ID del canal (job) asociado al buffer de la terminal
	local job_id = v.b[te_buf].terminal_job_id
	if not job_id then
		return
	end

	-- En Windows (CMD y PowerShell), 'cd /d' funciona en CMD y 'cd' con comillas funciona en ambos.
	-- Para máxima compatibilidad en Windows y Linux:
	local escaped_dir = dir:gsub('"', '\\"')
	local cd_cmd = fun.has("win32") == 1 and string.format('cd /d "%s"\r', escaped_dir)
		or string.format('cd "%s"\n', escaped_dir)

	-- Si tu shell por defecto en Windows es PowerShell, usa esta línea en lugar de 'cd /d':
	-- local cd_cmd = string.format('Set-Location -LiteralPath "%s"\r', escaped_dir)

	api.nvim_chan_send(job_id, cd_cmd)
end

---@return nil
local function openTerminal()
	local target_dir = get_target_dir()

	if not te_buf or fun.bufexists(te_buf) ~= 1 then
		cmd("sp | winc J | res 10")
		if fun.isdirectory(target_dir) == 1 then
			cmd("lcd " .. fun.fnameescape(target_dir))
		end
		cmd("te")
		te_win_id = getid()
		te_buf = fun.bufnr("%")
	elseif te_win_id and gotoid(te_win_id) ~= 1 then
		cmd("sb " .. te_buf .. "| winc J | res 10")
		te_win_id = getid()
		if fun.isdirectory(target_dir) == 1 then
			cmd("lcd " .. fun.fnameescape(target_dir))
		end
		sync_terminal_dir(target_dir)
	end

	cmd("startinsert")
end

---@return nil
local function hideTerminal()
	if te_win_id and gotoid(te_win_id) == 1 then
		cmd("hide")
	end
end

---@return nil
function ToggleTerminal()
	if te_win_id and gotoid(te_win_id) == 1 then
		hideTerminal()
	else
		openTerminal()
	end
end
