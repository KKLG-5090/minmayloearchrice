-- Use the same wallpaper palette that DMS generates for Kitty.
local theme_file = vim.fn.expand("~/.config/kitty/dank-theme.conf")
local palette = {}

if vim.fn.filereadable(theme_file) == 1 then
  for _, line in ipairs(vim.fn.readfile(theme_file)) do
    local name, color = line:match("^%s*([%w_]+)%s+(#%x%x%x%x%x%x)%s*$")
    if name then
      palette[name] = color
    end
  end
end

local bg = palette.background or "#101417"
local fg = palette.foreground or "#e0e3e8"
local function blend(a, b, ratio)
  local result = "#"
  for i = 2, 6, 2 do
    local x = tonumber(a:sub(i, i + 1), 16)
    local y = tonumber(b:sub(i, i + 1), 16)
    result = result .. string.format("%02x", math.floor(x * ratio + y * (1 - ratio) + 0.5))
  end
  return result
end

local r, g, b = tonumber(bg:sub(2, 3), 16), tonumber(bg:sub(4, 5), 16), tonumber(bg:sub(6, 7), 16)
local light = (0.2126 * r + 0.7152 * g + 0.0722 * b) > 128
local accent = palette.color6 or "#06677f"
local blue = palette.color4 or accent
local green = palette.color2 or accent
local yellow = palette.color3 or accent
local red = palette.color1 or accent
local purple = palette.color5 or accent
local dim = blend(fg, bg, light and 0.48 or 0.55)
local surface = blend(fg, bg, light and 0.055 or 0.085)
local raised = blend(fg, bg, light and 0.10 or 0.14)
local selected = blend(accent, bg, light and 0.20 or 0.25)

vim.cmd("highlight clear")
vim.o.background = light and "light" or "dark"
vim.g.colors_name = "dms-kitty"
vim.opt.termguicolors = true

local groups = {
  Normal = { fg = fg, bg = "NONE" },
  NormalNC = { fg = fg, bg = "NONE" },
  NormalFloat = { fg = fg, bg = surface },
  FloatBorder = { fg = accent, bg = surface },
  FloatTitle = { fg = accent, bg = surface, bold = true },
  SignColumn = { bg = "NONE" },
  EndOfBuffer = { fg = bg, bg = "NONE" },
  CursorLine = { bg = surface },
  CursorColumn = { bg = surface },
  CursorLineNr = { fg = accent, bg = surface, bold = true },
  LineNr = { fg = dim },
  Visual = { bg = selected },
  Search = { fg = bg, bg = yellow },
  IncSearch = { fg = bg, bg = accent, bold = true },
  CurSearch = { fg = bg, bg = accent, bold = true },
  Pmenu = { fg = fg, bg = surface },
  PmenuSel = { fg = bg, bg = accent, bold = true },
  PmenuSbar = { bg = raised },
  PmenuThumb = { bg = accent },
  StatusLine = { fg = fg, bg = raised },
  StatusLineNC = { fg = dim, bg = surface },
  WinSeparator = { fg = raised },
  ColorColumn = { bg = surface },
  Folded = { fg = accent, bg = surface },
  MatchParen = { fg = accent, bg = selected, bold = true },
  Comment = { fg = dim, italic = true },
  Constant = { fg = purple },
  String = { fg = green },
  Character = { fg = green },
  Number = { fg = purple },
  Boolean = { fg = purple },
  Identifier = { fg = fg },
  Function = { fg = blue },
  Statement = { fg = red },
  Keyword = { fg = red },
  Operator = { fg = accent },
  PreProc = { fg = purple },
  Type = { fg = yellow },
  Special = { fg = accent },
  Underlined = { fg = blue, underline = true },
  Error = { fg = red, bold = true },
  Todo = { fg = bg, bg = yellow, bold = true },
  DiagnosticError = { fg = red },
  DiagnosticWarn = { fg = yellow },
  DiagnosticInfo = { fg = blue },
  DiagnosticHint = { fg = accent },
  DiffAdd = { bg = blend(green, bg, 0.18) },
  DiffChange = { bg = blend(blue, bg, 0.18) },
  DiffDelete = { bg = blend(red, bg, 0.18) },
  DiffText = { bg = blend(blue, bg, 0.28) },
  Directory = { fg = blue },
  Title = { fg = accent, bold = true },
  NonText = { fg = dim },
  SpecialKey = { fg = dim },
  ["@comment"] = { link = "Comment" },
  ["@string"] = { link = "String" },
  ["@number"] = { link = "Number" },
  ["@boolean"] = { link = "Boolean" },
  ["@function"] = { link = "Function" },
  ["@function.call"] = { link = "Function" },
  ["@keyword"] = { link = "Keyword" },
  ["@keyword.function"] = { link = "Keyword" },
  ["@type"] = { link = "Type" },
  ["@type.builtin"] = { link = "Type" },
  ["@variable"] = { fg = fg },
  ["@variable.builtin"] = { fg = accent },
  ["@property"] = { fg = blue },
  ["@operator"] = { link = "Operator" },
  ["@punctuation.delimiter"] = { fg = dim },
}

for name, style in pairs(groups) do
  vim.api.nvim_set_hl(0, name, style)
end
for i = 0, 15 do
  vim.g["terminal_color_" .. i] = palette["color" .. i] or fg
end
