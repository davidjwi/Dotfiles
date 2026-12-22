vim.o.number 		= true
vim.o.relativenumber 	= true
vim.o.guifont		= 'Source Code Pro:h16'
-- vim.o.colorscheme	= gruvbox
vim.g.mapleader 	= "\\" 
require("config.lazy")

-- Map \c to copy to the system clipboard
-- Visual mode: \c copies the selection. Normal mode: \c takes a motion (\cc line, \ciw word)
vim.keymap.set({ "n", "v" }, "<leader>c", '"+y', { desc = "Copy to system clipboard" })
vim.keymap.set("n", "<leader>cc", '"+yy', { desc = "Copy line to system clipboard" })
-- Map \C to copy the whole file to the system clipboard
vim.keymap.set("n", "<leader>C", "<cmd>%y+<CR>", { desc = "Copy whole file to system clipboard" })

-- Neovideo specific config, else nvim
if vim.g.neovide then
	    -- Put anything you want to happen only in Neovide here
end
