require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "nvimtree toggle window" })
pcall(vim.keymap.del, "n", "<C-n>")

require("term_mgr").setup()
require("start_page").setup()


-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
