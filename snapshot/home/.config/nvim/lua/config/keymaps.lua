-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local function toggle_codex()
  -- Codex keeps the composer tint it detected at startup after a theme switch.
  -- Plain terminal colors keep its prompt readable in both DMS modes.
  for _, terminal in ipairs(Snacks.terminal.list()) do
    local info = vim.b[terminal.buf].snacks_terminal
    if info and vim.deep_equal(info.cmd, { "codex" }) and (not info.env or info.env.NO_COLOR ~= "1") then
      terminal:hide()
    end
  end
  Snacks.terminal.toggle({ "codex" }, {
    env = { NO_COLOR = "1" },
    win = { position = "right", width = 0.4 },
  })
end

vim.keymap.set({ "n", "t" }, "<M-c>", toggle_codex, { desc = "Toggle Codex" })
vim.keymap.set("n", "<leader>ac", toggle_codex, { desc = "Toggle Codex" })
