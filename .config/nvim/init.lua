-- Neovim starter config. Small on purpose: features are added one at a time.
-- Vim keeps its own ~/.vimrc; nothing here changes it.


-- ---------------------------------------------------------------- Options ---

vim.g.mapleader = ","

vim.opt.ignorecase = true        -- search ignores case...
vim.opt.smartcase = true         -- ...unless the pattern has capitals
vim.opt.showmatch = true         -- flash the matching bracket
vim.opt.linebreak = true         -- wrap at words
vim.opt.showbreak = ">> "
vim.opt.swapfile = false
vim.opt.writebackup = false
vim.opt.signcolumn = "yes"       -- keep the text from jumping sideways
vim.opt.mouse = ""               -- the terminal keeps the mouse, as in vim

-- Linux kernel style: real tabs, 8 wide (a project's .editorconfig wins)
vim.opt.expandtab = false
vim.opt.tabstop = 8
vim.opt.shiftwidth = 8
vim.opt.cinoptions = ":0,l1,t0,g0"


-- ------------------------------------------------------------------- Keys ---
-- The ones used most in .vimrc

local map = vim.keymap.set

map("n", ";", ":")
map("i", "jk", "<Esc>")
map("n", "0", "^")
map("n", "<Space>", "/")
map("n", "<leader><CR>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>")
map("n", "<leader>e", "<cmd>edit $MYVIMRC<CR>")

map("n", "<Up>", "gk")
map("n", "<Down>", "gj")
map("n", "<Left>", "<cmd>bprevious<CR>")
map("n", "<Right>", "<cmd>bnext<CR>")

map("n", "<leader>co", "<cmd>copen<CR>")
map("n", "<leader>cc", "<cmd>cclose<CR>")


-- ---------------------------------------------------------------- Plugins ---
-- vim.pack is built in. Update with :lua vim.pack.update()

vim.pack.add({
	"https://github.com/ellisonleao/gruvbox.nvim",
	"https://github.com/ibhagwan/fzf-lua",
}, { confirm = false })


-- ----------------------------------------------------------------- Colors ---

vim.opt.background = "dark"
require("gruvbox").setup({ transparent_mode = true })
vim.cmd.colorscheme("gruvbox")


-- ----------------------------------------------------------- Fuzzy finder ---

local fzf = require("fzf-lua")
fzf.setup({ defaults = { file_icons = false } })

map("n", "<C-p>", fzf.files, { desc = "Find files" })
map("n", "<leader>b", fzf.buffers, { desc = "Open buffers" })
map("n", "<leader>g", fzf.live_grep, { desc = "Search text in files" })


-- ------------------------------------------------------------ Tree-sitter ---
-- Neovim brings parsers for C, Lua, Markdown and Vim help. Other languages
-- keep the classic highlighting.

vim.api.nvim_create_autocmd("FileType", {
	callback = function(ev)
		pcall(vim.treesitter.start, ev.buf)
	end,
})


-- ----------------------------------------------------------- LSP (clangd) ---
-- clangd needs compile_commands.json at the project root

vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--header-insertion=never",
		"--query-driver=/usr/bin/*gcc,/usr/bin/*g++",
	},
	filetypes = { "c", "cpp" },
	root_markers = { "compile_commands.json", ".git" },
})

if vim.fn.executable("clangd") == 1 then
	vim.lsp.enable("clangd")
end

-- Same keys as in .vimrc. K (docs), [d and ]d (errors) are built in.
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local function lmap(keys, action, desc)
			map("n", keys, action, { buffer = ev.buf, desc = desc, nowait = true })
		end

		lmap("gd", vim.lsp.buf.definition, "Go to definition")
		lmap("gD", vim.lsp.buf.declaration, "Go to declaration")
		lmap("gr", vim.lsp.buf.references, "References")
		lmap("gi", vim.lsp.buf.implementation, "Go to implementation")
		lmap("gt", vim.lsp.buf.type_definition, "Go to type")
		lmap("<leader>rn", vim.lsp.buf.rename, "Rename")
		lmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
		lmap("<leader>ld", vim.diagnostic.setloclist, "List errors")
	end,
})

-- Show the full message for the line the cursor is on
vim.diagnostic.config({ virtual_text = false, virtual_lines = { current_line = true } })


-- ---------------------------------------------- Format on save (C, C++) ---
-- As in .vimrc:
--   file tracked in git: only the lines changed since the last commit or
--   "git add", so saving never reformats code you didn't touch
--   new file, or not in git: the whole file
-- Only where the project has a .clang-format.
-- ,C turns it off and on; ,cf formats by hand (file or selection)

local format_on_save = true
local told_missing = false

-- Line ranges that differ from git's copy, or nil if git doesn't track the file
local function changed_ranges(file, text)
	local git = vim.system({
		"git", "-C", vim.fs.dirname(file), "show", ":./" .. vim.fs.basename(file),
	}):wait()
	if git.code ~= 0 then
		return nil
	end

	local ranges = {}
	for _, hunk in ipairs(vim.text.diff(git.stdout, text, { result_type = "indices" })) do
		local first, count = hunk[3], hunk[4]
		if count > 0 then
			table.insert(ranges, { first, first + count - 1 })
		end
	end
	return ranges
end

-- Format the given line ranges, or the whole file when ranges is nil
local function clang_format(buf, ranges)
	if vim.fn.executable("clang-format") == 0 then
		if not told_missing then
			vim.notify("clang-format is not installed: saved without formatting", vim.log.levels.WARN)
			told_missing = true
		end
		return
	end

	local file = vim.api.nvim_buf_get_name(buf)
	local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
	local cmd = {
		"clang-format", "--style=file", "--fallback-style=none", "--assume-filename=" .. file,
	}
	for _, r in ipairs(ranges or {}) do
		table.insert(cmd, ("--lines=%d:%d"):format(r[1], r[2]))
	end

	local out = vim.system(cmd, { stdin = text, cwd = vim.fs.dirname(file) }):wait()
	if out.code ~= 0 then
		vim.notify("clang-format: " .. vim.trim(out.stderr), vim.log.levels.ERROR)
		return
	end

	-- Replace only the lines that changed, last first, so the cursor and marks stay put
	local new = vim.split(out.stdout, "\n")
	local hunks = vim.text.diff(text, out.stdout, { result_type = "indices" })
	for i = #hunks, 1, -1 do
		local old_first, old_count, new_first, new_count = unpack(hunks[i])
		local start = old_count == 0 and old_first or old_first - 1
		local lines = new_count == 0 and {} or vim.list_slice(new, new_first, new_first + new_count - 1)
		vim.api.nvim_buf_set_lines(buf, start, start + old_count, false, lines)
	end
end

vim.api.nvim_create_autocmd("BufWritePre", {
	callback = function(ev)
		if not format_on_save or not vim.tbl_contains({ "c", "cpp" }, vim.bo[ev.buf].filetype) then
			return
		end
		local file = vim.api.nvim_buf_get_name(ev.buf)
		local text = table.concat(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false), "\n") .. "\n"
		local ranges = changed_ranges(file, text)
		if ranges == nil or #ranges > 0 then
			clang_format(ev.buf, ranges)
		end
	end,
})

map("n", "<leader>C", function()
	format_on_save = not format_on_save
	vim.notify("clang-format on save: " .. (format_on_save and "on" or "off"))
end, { desc = "Format on save on/off" })

map("n", "<leader>cf", function()
	clang_format(0, nil)
end, { desc = "Format the file" })

map("x", "<leader>cf", function()
	local a, b = vim.fn.line("v"), vim.fn.line(".")
	clang_format(0, { { math.min(a, b), math.max(a, b) } })
end, { desc = "Format the selection" })
