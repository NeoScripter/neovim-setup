local M = {}

local utf8 = require("lua-utf8")

local function is_valid_char(char)
	local cyrillic =
		"ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯфисвуапршолдьтщзйкыегмцчня"

	return (utf8.match(char, "%s") ~= nil) or (utf8.find(cyrillic, char) ~= nil)
end

function M.run()
	local line = vim.api.nvim_get_current_line()

	line = line:gsub("\'", "\\\'")

	local grep_cyrillic = string.format([[echo '%s' | grep -Eo '[а-яА-Я]+']], line)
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

    local replacement = utf8.lower(sentence)
    replacement = utf8.gsub(replacement, " ", "_")
    replacement = "<?= $hive->get(\\'web." .. replacement .. "\\') ?>"


	local replace = string.format([[echo '%s' | sed -e 's/%s/%s/g']], line, sentence, replacement)
	local output = vim.fn.system(replace)

	-- print(output:gsub('\n', ''))
	-- <p class='text-base'>Вы уверены что хотите удалить свой аккаунт?</p>
    local one_line = output:gsub('\n', '')
	vim.api.nvim_set_current_line(one_line)
    -- print(one_line)

	-- local cmd = string.format([[fd '%s' -t f -i -E node_modules -E dist -E build -E vendor -E .git]], filename)
	-- local matched_files = vim.fn.split(vim.fn.system(cmd), "\n")
end

return M

-- <p class="text-base">ы уверены что хотите удалить свой аккаунт?</p>
