-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Moverse entre ventanas directamente desde una terminal (como el panel de Claude)
vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Ir a la ventana izquierda" })
vim.keymap.set("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Ir a la ventana de abajo" })
vim.keymap.set("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Ir a la ventana de arriba" })
vim.keymap.set("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Ir a la ventana derecha" })

-- Abrir/cerrar la terminal con Alt+t (Ctrl+/ no va bien en teclado español)
vim.keymap.set({ "n", "t" }, "<M-t>", function()
  Snacks.terminal(nil, { cwd = LazyVim.root() })
end, { desc = "Terminal (raíz del proyecto)" })

-- Teclado español: ñ y ç hacen de [ y ] (anterior / siguiente)
vim.keymap.set({ "n", "x", "o" }, "ñ", "[", { remap = true, desc = "Anterior ([)" })
vim.keymap.set({ "n", "x", "o" }, "ç", "]", { remap = true, desc = "Siguiente (])" })
