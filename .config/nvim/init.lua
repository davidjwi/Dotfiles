vim.o.number 		= true
vim.o.relativenumber 	= true
vim.o.guifont		= 'Source Code Pro:h16'
-- vim.o.colorscheme	= gruvbox
vim.g.mapleader 	= "\\" 
require("config.lazy")

-- Neovideo specific config, else nvim
if vim.g.neovide then
	    -- Put anything you want to happen only in Neovide here
end
