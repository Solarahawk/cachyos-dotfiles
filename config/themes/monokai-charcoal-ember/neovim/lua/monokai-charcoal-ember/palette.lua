-- Monokai Charcoal Ember palette.
-- The colors come from the orange variant of Ember High Contrast for VS Code
-- (vscode-ember-high-contrast, PALETTE in generate_themes.py), with the background changed to "coal" (#000c18).

local M = {
  bg = "#000c18", -- coal
  fg = "#FFFFFF",

  -- Accents
  orange = "#E96401", -- the variant's accent
  red = "#F43F1A",
  yellow = "#F9B031",
  green = "#19FC8E",
  blue = "#02B5FC",
  purple = "#AE81FF",
  cyan = "#43B9D8",
  cerise = "#AB395B",

  -- Neutrals
  white = "#F1F1F1",
  ivory = "#F8F8F0",
  smoke = "#CFCFC2",
  gray = "#8F8F8F",
  dim_gray = "#787878",
  charcoal = "#505050",
  soot = "#3B3A32",
  midnight = "#101010",

  -- Tints
  indigo = "#3924BE", -- selection
  mahogany = "#2C120B", -- line highlight
  gold = "#FFE792",
  khaki = "#75715E",
  teal = "#31958A",
  rose = "#892F46",

  -- The theme's terminal.ansi* colors, in ANSI order (black, red, green, yellow, blue, magenta, cyan, white)
  terminal = { "#8F8F8F", "#F43F1A", "#98D800", "#F9B031", "#5CCAEF", "#F57F00", "#A57FFF", "#F1F1F1" },
}

--- Mixes a color over the background, standing in for VS Code's #RRGGBBAA alpha.
--- @param color string "#RRGGBB"
--- @param alpha integer 0-255, the AA byte of the VS Code color
--- @param base? string "#RRGGBB" to mix over (default: M.bg)
--- @return string
function M.blend(color, alpha, base)
  base = base or M.bg
  local a = alpha / 255
  local function channel(i)
    local c = tonumber(color:sub(i, i + 1), 16)
    local b = tonumber(base:sub(i, i + 1), 16)
    return math.floor(c * a + b * (1 - a) + 0.5)
  end
  return string.format("#%02X%02X%02X", channel(2), channel(4), channel(6))
end

-- Blended UI colors, named after the VS Code keys they come from
M.border = M.blend(M.orange, 0x75) -- contrastBorder, panel and split borders
M.hover = M.blend(M.orange, 0x25) -- tab.hoverBackground
M.search = M.blend(M.orange, 0x66) -- editor.findMatchHighlightBackground
M.menu_sel = M.blend(M.orange, 0x75) -- editorSuggestWidget.selectedBackground
M.thumb = M.blend(M.orange, 0x70) -- scrollbarSlider.hoverBackground
M.diff_add = M.blend(M.teal, 0x55) -- diffEditor.insertedTextBackground
M.diff_delete = M.blend(M.rose, 0x88) -- diffEditor.removedTextBackground
M.diff_change = M.blend(M.yellow, 0x20) -- markup.changed, as a background
M.diff_text = M.blend(M.yellow, 0x50)

return M
