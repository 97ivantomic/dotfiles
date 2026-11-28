-- Insert mode
vim.keymap.set("i", "jk", "<Esc>")
-- <C-w> deletes the previous word; these add the macOS and Windows keys for it
-- vim.keymap.set("i", "<M-BS>", "<C-w>", { desc = "Delete previous word" })
-- vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete previous word" })

-- Visual mode
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv", { silent = true })
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv", { silent = true })
