local M = {}

function M.run()
	local notes_dir = vim.fn.expand("~/Documents/notes")

	vim.ui.input({ prompt = "Enter the new note name: " }, function(name)
		if name == nil or name == "" then
			vim.api.nvim_echo({ { "\n ✗ Process aborted" } }, false, {})
			return
		end

		name = name:gsub("%.md$", "")
		vim.fn.mkdir(notes_dir, "p")

		local path = notes_dir .. "/" .. name .. ".md"

		if vim.fn.filereadable(path) == 1 then
			local base, num = name:match("^(.-)_(%d+)$")
			base = base or name
			num = tonumber(num) or 0

			repeat
				num = num + 1
				path = notes_dir .. "/" .. base .. "_" .. num .. ".md"
			until vim.fn.filereadable(path) == 0
		end

		vim.cmd.edit(path)
	end)
end

return M
