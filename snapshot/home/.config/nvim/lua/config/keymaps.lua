-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local function toggle_codex()
  Snacks.terminal.toggle({ "codex" }, {
    win = { position = "right", width = 0.4 },
  })
end

vim.keymap.set({ "n", "t" }, "<M-c>", toggle_codex, { desc = "Toggle Codex" })
vim.keymap.set("n", "<leader>ac", toggle_codex, { desc = "Toggle Codex" })
