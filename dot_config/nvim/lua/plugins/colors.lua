-- Colors: the Streetlight colorscheme lives in colors/streetlight.lua
-- (rendered by chezmoi from .chezmoidata/palette.yaml).
vim.cmd.colorscheme("streetlight")

-- Keep the terminal's background (transparency), as before.
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })

return {
    {
	"nvim-lualine/lualine.nvim",
	dependencies = {
	    "nvim-tree/nvim-web-devicons",
	},
	opts = {
	    options = { theme = "auto" },
	},
    },
}
