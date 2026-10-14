local M = {}

function M.run()
	vim.ui.input({
		prompt = "Enter the new note name: ",
	}, function(new_name)
		if new_name == nil or new_name == "" then
			echo_error("Filename was not supplied")
			return
		end

		local dir = vim.fn.expand("~/Documents/notes/")
		local cmd = string.format([[fd -t f -i -E .git '%s' '%s']], new_name, dir)

		local matched_files = vim.fn.split(vim.fn.system(cmd), "\n")

		if #matched_files == 1 then
			new_name = new_name .. "_2"
		elseif #matched_files > 1 then
			local qnt = #matched_files
			local vol = qnt + 1
			new_name = new_name .. "_" .. vol
		end

		local path = dir .. new_name .. ".md"
		vim.fn.system(string.format([[touch '%s']], path))

		vim.cmd("e " .. path)

		vim.api.nvim_buf_set_lines(vim.api.nvim_get_current_buf(), 0, -1, false, { new_name, "" })
	end)
end

return M
