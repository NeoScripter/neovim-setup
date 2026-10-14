return {
	"andrewferrier/wrapping.nvim",
	enabled = true,
	config = function()
		require("wrapping").soft_wrap_mode()
	end,
}
