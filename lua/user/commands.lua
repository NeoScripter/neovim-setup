vim.api.nvim_create_user_command(
	"NumCalculatePercentage",
	require("user.utils.number.get_percentage").run,
	{ desc = "Get the percentage of one number relative to the other" }
)

vim.api.nvim_create_user_command(
	"NumToRem",
	require("user.utils.number.convert_to_rem").run,
	{ desc = "Convert a number to rem" }
)

vim.api.nvim_create_user_command(
	"NumToTailwind",
	require("user.utils.number.convert_to_tailwind").run,
	{ desc = "Convert a number to a tailwind class" }
)

vim.api.nvim_create_user_command(
	"CssUtils",
	require("user.utils.css.css_utils_menu").run,
	{ desc = "Open CSS utility menu" }
)
vim.api.nvim_create_user_command(
	"ReactUtils",
	require("user.utils.react.react_utils_menu").run,
	{ desc = "Open React utility menu" }
)

vim.api.nvim_create_user_command(
	"ImageUtils",
	require("user.utils.images.image_utils_menu").run,
	{ desc = "Open image utility menu" }
)
vim.api.nvim_create_user_command("OrganizeComponent", require("user.utils.organize_component").run, {})

-- Create a custom command to edit Downloads directory with Oil
vim.api.nvim_create_user_command("EditDownloads", require("user.utils.edit-downloads").run, {
	desc = "Edit downloads directory",
})

vim.api.nvim_create_user_command("AddNote", require("user.utils.notes.add_note").run, {
	desc = "Add a note",
})

vim.api.nvim_create_user_command("Undotree", function(opts)
	local args = opts.fargs
	local cmd = args[1]

	local cb = require("undotree")[cmd]

	if cmd == "setup" or cb == nil then
		vim.notify("Invalid subcommand: " .. (cmd or ""), vim.log.levels.ERROR)
	else
		cb()
	end
end, {
	nargs = 1,
	complete = function(arg_lead)
		return vim.tbl_filter(function(cmd)
			return vim.startswith(cmd, arg_lead)
		end, { "toggle", "open", "close" })
	end,
	desc = "Undotree command with subcommands: toggle, open, close",
})

local group_id = nil

local function toggle_update_assets_autocmd()
	if group_id ~= nil then
		vim.api.nvim_del_augroup_by_id(group_id)
		group_id = nil
		print("Auto build: disabled")
		return
	end

	group_id = vim.api.nvim_create_augroup("hot-module-refresh", { clear = true })

	local cb = function()
		-- local command = "npm run build > /dev/null 2>&1 || ~/.config/i3/i3-utils/nvim/ws9_f5.sh;"
		local command = "npm run build > /dev/null 2>&1 && ~/.config/i3/i3-utils/nvim/ws9_f5.sh;"
		-- local command = "~/.config/i3/i3-utils/nvim/ws9_f5.sh;"
		-- local command = "npm run build > /dev/null 2>&1;"
		-- local command = "sleep 0.25 && ~/.config/i3/i3-utils/nvim/ws9_f5.sh;"
		vim.fn.jobstart(command, {
			stdout_buffered = true,
			on_stderr = function(_, data)
				if data then
					print(table.concat(data, "\n"))
				end
			end,
		})
	end

	cb()

	vim.api.nvim_create_autocmd("BufWritePost", {
		group = group_id,
		pattern = { "*.php", "*.html", "*.scss", "*.css", "*.ts", "*.js", "*.jsx", "*.tsx", "*.rs", "*.stpl" },
		callback = cb,
	})

	print("Auto build: enabled")
end

local go_job_id = nil

vim.api.nvim_create_autocmd("BufWritePost", {
	group = vim.api.nvim_create_augroup("GoAutoUpdate", { clear = true }),
	pattern = { "*.go" },
	callback = function()
		if go_job_id ~= nil then
			vim.fn.jobstop(go_job_id)
		end

		go_job_id = vim.fn.jobstart({ "go", "run", "main.go" }, {
			stdout_buffered = true,
			on_stdout = function(_, data)
				if data then
					for _, val in pairs(data) do
						if val ~= nil and val ~= "" then
							print(val)
						end
					end
				end
			end,
			on_stderr = function(_, data)
				if data then
					for _, val in pairs(data) do
						if val ~= nil and val ~= "" then
							print(val)
						end
					end
				end
			end,
		})
	end,
})

vim.api.nvim_create_user_command("ToggleAutoBuild", toggle_update_assets_autocmd, {
	desc = "Toggle Auto Build and Update Frontend Assets When Any File Changes",
})

local search_term = "style"

vim.keymap.set("n", "<leader>w", function()
	require("user.utils.css.css_helper").run(search_term)
end, { desc = "Open css file" })

vim.api.nvim_create_user_command("ChangeCSSFileSearchTerm", function()
	local input = vim.fn.input("Enter CSS file name: ")

	if input == nil then
		echo_error("No search term supplied")
		return
	end

	search_term = input
end, {})

-- Open help in vertical split
vim.api.nvim_create_autocmd("FileType", {
	pattern = "help",
	command = "wincmd L",
})

-- No auto continue comments on new line
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("no_auto_comment", {}),
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- Syntax highlighting for dotenv files
vim.api.nvim_create_autocmd("BufRead", {
	group = vim.api.nvim_create_augroup("dotenv_ft", { clear = true }),
	pattern = { ".env", ".env.*" },
	callback = function()
		vim.bo.filetype = "dosini"
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "TSUpdate",
	callback = function()
		require("nvim-treesitter.parsers").stpl = {
			install_info = {
				url = "https://github.com/NeoScripter/treesitter-sailfish",
				branch = "main", -- only needed if different from default branch
				queries = "queries/neovim", -- also install queries from given directory
			},
		}
	end,
})
-- vim.api.nvim_create_autocmd({
-- 	"BufNewFile",
-- 	"BufRead",
-- }, {
-- 	pattern = "*.stpl",
-- 	callback = function()
-- 		vim.cmd("set ft=html")
-- 	end,
-- })
-- vim.keymap.set("n", "<leader>m", function()
-- 	require("user.utils.react.react_convert_imports_to_aliases").run()
-- end)

-- vim.api.nvim_create_user_command("ReplaceDict", require("user.utils.str.replace-dict").run, {
-- 	desc = "replace directory",
-- })
