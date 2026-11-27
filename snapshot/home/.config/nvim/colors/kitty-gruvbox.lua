-- Gruvbox Dark colors matching kitty's current-theme.conf.
vim.cmd("highlight clear")
vim.o.background = "dark"
vim.g.colors_name = "kitty-gruvbox"
vim.opt.termguicolors = true

local p = {
  bg = "#282828", bg0 = "#1d2021", bg1 = "#3c3836", bg2 = "#504945",
  fg = "#ebdbb2", dim = "#a89984", gray = "#928374", red = "#fb4934",
  green = "#b8bb26", yellow = "#fabd2f", blue = "#83a598", purple = "#d3869b",
  aqua = "#8ec07c", orange = "#fe8019",
}
local groups = {
  Normal = { fg = p.fg, bg = p.bg }, NormalFloat = { fg = p.fg, bg = p.bg1 },
  FloatBorder = { fg = p.gray, bg = p.bg1 }, SignColumn = { bg = p.bg },
  CursorLine = { bg = p.bg1 }, CursorLineNr = { fg = p.yellow, bold = true },
  LineNr = { fg = p.gray }, Visual = { bg = p.bg2 }, Search = { fg = p.bg, bg = p.yellow },
  IncSearch = { fg = p.bg, bg = p.orange }, Pmenu = { fg = p.fg, bg = p.bg1 },
  PmenuSel = { fg = p.bg, bg = p.blue }, StatusLine = { fg = p.fg, bg = p.bg2 },
  StatusLineNC = { fg = p.gray, bg = p.bg1 }, VertSplit = { fg = p.bg2 },
  WinSeparator = { fg = p.bg2 }, ColorColumn = { bg = p.bg1 },
  Comment = { fg = p.gray, italic = true }, Constant = { fg = p.purple },
  String = { fg = p.green }, Character = { fg = p.green }, Number = { fg = p.purple },
  Identifier = { fg = p.blue }, Function = { fg = p.green }, Statement = { fg = p.red },
  Keyword = { fg = p.red }, Operator = { fg = p.orange }, PreProc = { fg = p.aqua },
  Type = { fg = p.yellow }, Special = { fg = p.orange }, Underlined = { fg = p.blue, underline = true },
  Error = { fg = p.red, bold = true }, Todo = { fg = p.yellow, bold = true },
  DiagnosticError = { fg = p.red }, DiagnosticWarn = { fg = p.yellow },
  DiagnosticInfo = { fg = p.blue }, DiagnosticHint = { fg = p.aqua },
  DiffAdd = { bg = "#32361a" }, DiffChange = { bg = "#0d3138" },
  DiffDelete = { fg = p.red, bg = "#3c1f1e" }, DiffText = { bg = "#1b4b51" },
  Directory = { fg = p.blue }, Title = { fg = p.green, bold = true },
  NonText = { fg = p.bg2 }, SpecialKey = { fg = p.bg2 },
}
for name, style in pairs(groups) do
  vim.api.nvim_set_hl(0, name, style)
end
for i, color in ipairs({ "#3c3836", "#cc241d", "#98971a", "#d79921", "#458588", "#b16286", "#689d6a", "#a89984", p.gray, p.red, p.green, p.yellow, p.blue, p.purple, p.aqua, "#fbf1c7" }) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
