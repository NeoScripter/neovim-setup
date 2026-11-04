local M = {}

function M.run()
	local s_key = "qquila1"
	local e_key = "qquila2"
	local line = vim.api.nvim_get_current_line()

	local pos = vim.api.nvim_win_get_cursor(0)
	local current_buf = vim.api.nvim_get_current_buf()

	if line:match(e_key) ~= nil then
		return
	end

	if line:match(s_key) ~= nil then
		vim.api.nvim_buf_set_text(current_buf, pos[1] - 1, pos[2] + 1, pos[1] - 1, pos[2] + 1, { e_key, "" })
	else
		vim.api.nvim_buf_set_text(current_buf, pos[1] - 1, pos[2] + 1, pos[1] - 1, pos[2] + 1, { s_key })
	end
end

return M

-- <p class="text-base">Если почувствуете, что Нинкомпуп стала для вас местом, куда хочется заглядывать снова, откройте всё пространство Нинкомпуп или пользуйтесь только теми инструментами, - которые стали вам особенно близки.qquila1</p>

-- 'description' => qquila1Одна руна — один знак. То, что важно услышать сегодня.qquila2,

-- 'description' => qquila1Три руны — три нити: прошлое, которое уже сплетено, настоящее, которое плетётся сейчас, и то, что только начинает проявляться. qquila2,
