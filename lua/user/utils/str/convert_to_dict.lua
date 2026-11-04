local M = {}

local utf8 = require("lua-utf8")

function M.run()
	local line = vim.api.nvim_get_current_line()
	local initial_buffer = vim.api.nvim_get_current_buf()

	line = line:gsub("'", "\\'")

	local grep_cyrillic = string.format([[echo '%s' | grep -Eo '[а-яА-Я ]+']], line)
	local match = vim.fn.split(vim.fn.system(grep_cyrillic), "\n")

	local sentence = ""

	for key, value in pairs(match) do
		if key == #match then
			sentence = sentence .. value
		else
			sentence = sentence .. value .. " "
		end
	end

	if sentence == nil or sentence == "" then
		return
	end
	print(sentence)

	local replacement = utf8.lower(sentence)
	local lowercase = utf8.gsub(replacement, " ", "_")
	replacement = "<?= $hive->get(\\'web." .. lowercase .. "\\') ?>"

	local replace = string.format([[echo "%s" | sed -e "s/%s/%s/g"]], line, sentence, replacement)

	-- print(replacement)
	local output = vim.fn.system(replace)

	-- <p class='text-base'><?= $hive->get('web.вы_уверены_что_хотите_удалить_свой_аккаунт') ?>?</p>
	local one_line = output:gsub("\n", "")
	vim.api.nvim_set_current_line(one_line)

	-- local locales = { "en", "ru", "sr", "de" }
	-- -- local locales = { "en" }
	--
	-- for _, locale in pairs(locales) do
	-- 	-- local file_path = "lua/user/utils/str/" .. locale .. ".php"
	-- 	local file_path = "ui/data/dict/" .. locale .. ".php"
	--
	-- 	vim.cmd("e " .. file_path)
	--
	-- 	local duplicate = vim.fn.search(sentence, "wn")
	--
	-- 	if duplicate ~= 0 then
	-- 		vim.api.nvim_set_current_buf(initial_buffer)
	-- 		return
	-- 	end
	--
	-- 	vim.fn.search("'web' => [", "wc")
	-- 	local bufnr = vim.api.nvim_get_current_buf()
	-- 	local start_row = vim.api.nvim_win_get_cursor(0)[1]
	--
	-- 	local new_entry = "'" .. lowercase .. "'" .. " => " .. "'" .. sentence .. "',"
	-- 	vim.api.nvim_buf_set_lines(bufnr, start_row, start_row, false, { new_entry })
	-- 	vim.cmd("silent! write")
	--
	-- 	vim.api.nvim_set_current_buf(initial_buffer)
	-- end
end

return M

-- <p class="text-base">Если почувствуете, что Нинкомпуп стала для вас местом, куда хочется заглядывать снова, откройте всё пространство Нинкомпуп или пользуйтесь только теми инструментами, которые стали вам особенно близки.</p>
