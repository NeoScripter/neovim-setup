local M = {}

local utf8 = require("lua-utf8")

function M.run()
	local match = vim.fn.split(vim.fn.system(string.format([[rg -oI 'qquila1.+qquila2']])), "\n")

	local test_path = "replacement.txt"

	local snippets = {}

	for _, val in ipairs(match) do
		local key =
			utf8.lower(vim.fn.system(string.format([[echo '%s' | sed -e 's/\s/_/g' -e 's/[^а-яА-Я_]//g']], val)))
				:gsub("_+", "_")
				:gsub(" ", "")
				:gsub("\n", "")

		if key ~= nil and key ~= "" then
			snippets[key] = val
		end
	end

	for key in pairs(snippets) do
		if snippets[key] ~= nil and snippets[key] ~= "" then
			local code = '<?= $hive->get("web.' .. key .. '") ?>'

			local files = vim.fn.split(vim.fn.system(string.format([[rg -l "%s"]], snippets[key])), "\n")

			for _, file in ipairs(files) do
				vim.fn.system(string.format([[sed -i "s/%s/%s/g" %s]], snippets[key], code, file))
			end

			local dict_entry = '"' .. key .. '" => "' .. snippets[key] .. '",'
			vim.fn.system(string.format([[echo '%s' >> %s]], dict_entry, test_path))
		end
	end
end

return M
