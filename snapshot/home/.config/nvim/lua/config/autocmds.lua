-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Refresh the wallpaper palette in open editors after DMS regenerates Kitty colors.
local theme_file = vim.fn.expand("~/.config/kitty/dank-theme.conf")
local function theme_mtime()
  local stat = vim.uv.fs_stat(theme_file)
  return stat and (stat.mtime.sec .. ":" .. stat.mtime.nsec) or nil
end
local last_mtime = theme_mtime()
vim.api.nvim_create_autocmd({ "FocusGained", "CursorHold", "BufEnter" }, {
  group = vim.api.nvim_create_augroup("dms_kitty_palette", { clear = true }),
  callback = function()
    local current = theme_mtime()
    if current and current ~= last_mtime then
      last_mtime = current
      if vim.g.colors_name == "dms-kitty" then
        vim.cmd.colorscheme("dms-kitty")
      end
    end
  end,
})
