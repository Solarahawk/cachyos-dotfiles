-- Lualine theme for Monokai Charcoal Ember. Section a takes a different accent color in each mode.
local p = require("monokai-charcoal-ember.palette")

local function mode(color)
  return {
    a = { fg = p.bg, bg = color, gui = "bold" },
    b = { fg = color, bg = p.hover },
    c = { fg = p.fg, bg = p.bg },
  }
end

return {
  normal = mode(p.orange),
  insert = mode(p.green),
  visual = mode(p.purple),
  replace = mode(p.red),
  command = mode(p.yellow),
  terminal = mode(p.blue),
  inactive = {
    a = { fg = p.border, bg = p.bg, gui = "bold" },
    b = { fg = p.border, bg = p.bg },
    c = { fg = p.border, bg = p.bg },
  },
}
