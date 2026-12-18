-- Monokai Charcoal Ember for Neovim (dark only).
-- The syntax colors follow the tokenColors of Ember High Contrast (orange); the UI follows its workbench colors.

local M = {}

--- @param p table palette (see palette.lua)
--- @return table<string, vim.api.keyset.highlight>
function M.groups(p)
  return {
    -- Editor
    Normal = { fg = p.fg, bg = p.bg },
    NormalNC = { link = "Normal" },
    NormalFloat = { fg = p.fg, bg = p.bg },
    FloatBorder = { fg = p.border, bg = p.bg },
    FloatTitle = { fg = p.orange, bg = p.bg, bold = true },
    FloatFooter = { fg = p.border, bg = p.bg },
    Cursor = { fg = p.bg, bg = p.orange },
    lCursor = { link = "Cursor" },
    CursorIM = { link = "Cursor" },
    TermCursor = { link = "Cursor" },
    CursorLine = { bg = p.mahogany },
    CursorColumn = { bg = p.mahogany },
    ColorColumn = { bg = p.mahogany },
    LineNr = { fg = p.orange },
    LineNrAbove = { link = "LineNr" },
    LineNrBelow = { link = "LineNr" },
    CursorLineNr = { fg = p.orange, bold = true },
    SignColumn = { bg = p.bg },
    CursorLineSign = { link = "SignColumn" },
    FoldColumn = { fg = p.dim_gray, bg = p.bg },
    CursorLineFold = { link = "FoldColumn" },
    Folded = { fg = p.gray, bg = p.mahogany },
    Visual = { bg = p.indigo },
    VisualNOS = { link = "Visual" },
    Search = { fg = p.fg, bg = p.search },
    IncSearch = { fg = p.fg, bg = p.orange, bold = true },
    CurSearch = { link = "IncSearch" },
    Substitute = { fg = p.bg, bg = p.red, bold = true },
    MatchParen = { fg = p.orange, bold = true, underline = true },
    NonText = { fg = p.gray },
    Whitespace = { fg = p.soot },
    SpecialKey = { fg = p.soot },
    EndOfBuffer = { fg = p.bg },
    Conceal = { fg = p.dim_gray },
    Directory = { fg = p.blue },
    Title = { fg = p.orange, bold = true },
    QuickFixLine = { bg = p.mahogany, bold = true },
    WinSeparator = { fg = p.border, bg = p.bg },
    VertSplit = { link = "WinSeparator" },

    -- Status, tabs, winbar
    StatusLine = { fg = p.orange, bg = p.bg },
    StatusLineNC = { fg = p.border, bg = p.bg },
    StatusLineTerm = { link = "StatusLine" },
    StatusLineTermNC = { link = "StatusLineNC" },
    TabLine = { fg = p.fg, bg = p.bg },
    TabLineFill = { bg = p.bg },
    TabLineSel = { fg = p.fg, bg = p.hover, bold = true },
    WinBar = { fg = p.orange, bg = p.bg },
    WinBarNC = { fg = p.border, bg = p.bg },

    -- Menus
    Pmenu = { fg = p.fg, bg = p.bg },
    PmenuSel = { fg = p.fg, bg = p.menu_sel, bold = true },
    PmenuKind = { fg = p.blue, bg = p.bg },
    PmenuKindSel = { fg = p.blue, bg = p.menu_sel },
    PmenuExtra = { fg = p.dim_gray, bg = p.bg },
    PmenuExtraSel = { fg = p.dim_gray, bg = p.menu_sel },
    PmenuMatch = { fg = p.yellow, bold = true },
    PmenuMatchSel = { fg = p.yellow, bg = p.menu_sel, bold = true },
    PmenuSbar = { bg = p.bg },
    PmenuThumb = { bg = p.thumb },
    PmenuBorder = { fg = p.orange, bg = p.bg },
    WildMenu = { link = "PmenuSel" },

    -- Messages
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.orange },
    MoreMsg = { fg = p.green },
    ModeMsg = { fg = p.fg, bold = true },
    MsgArea = { fg = p.fg },
    Question = { fg = p.green },

    -- Spelling
    SpellBad = { sp = p.red, undercurl = true },
    SpellCap = { sp = p.yellow, undercurl = true },
    SpellLocal = { sp = p.blue, undercurl = true },
    SpellRare = { sp = p.purple, undercurl = true },

    -- Syntax (Vim's standard groups)
    Comment = { fg = p.dim_gray },
    Constant = { fg = p.purple },
    String = { fg = p.yellow },
    Character = { fg = p.purple },
    Number = { fg = p.purple },
    Boolean = { fg = p.purple },
    Float = { fg = p.purple },
    Identifier = { fg = p.fg },
    Function = { fg = p.green },
    Statement = { fg = p.red, bold = true },
    Conditional = { link = "Statement" },
    Repeat = { link = "Statement" },
    Label = { link = "Statement" },
    Operator = { fg = p.red },
    Keyword = { fg = p.red, bold = true },
    Exception = { link = "Statement" },
    PreProc = { fg = p.red },
    Include = { link = "PreProc" },
    Define = { link = "PreProc" },
    Macro = { fg = p.green },
    PreCondit = { link = "PreProc" },
    Type = { fg = p.blue, italic = true },
    StorageClass = { fg = p.red, bold = true },
    Structure = { link = "Type" },
    Typedef = { link = "Type" },
    Special = { fg = p.purple },
    SpecialChar = { fg = p.purple },
    Tag = { fg = p.red, bold = true },
    Delimiter = { fg = p.fg },
    SpecialComment = { fg = p.dim_gray, bold = true },
    Debug = { fg = p.orange },
    Underlined = { underline = true },
    Ignore = { fg = p.soot },
    Error = { fg = p.ivory, bg = p.red, bold = true },
    Todo = { fg = p.bg, bg = p.yellow, bold = true },
    Added = { fg = p.green },
    Changed = { fg = p.yellow },
    Removed = { fg = p.red },

    -- Treesitter
    ["@variable"] = { fg = p.fg },
    ["@variable.builtin"] = { fg = p.green }, -- variable.language (this, self)
    ["@variable.parameter"] = { fg = p.orange, italic = true },
    ["@variable.member"] = { fg = p.fg },
    ["@constant"] = { fg = p.purple },
    ["@constant.builtin"] = { fg = p.purple },
    ["@constant.macro"] = { fg = p.purple },
    ["@module"] = { fg = p.blue, italic = true },
    ["@module.builtin"] = { fg = p.blue, italic = true },
    ["@label"] = { fg = p.red },
    ["@string"] = { link = "String" },
    ["@string.documentation"] = { fg = p.dim_gray },
    ["@string.regexp"] = { fg = p.yellow },
    ["@string.escape"] = { fg = p.purple },
    ["@string.special"] = { fg = p.purple },
    ["@string.special.symbol"] = { fg = p.purple },
    ["@string.special.url"] = { fg = p.blue, underline = true },
    ["@string.json"] = { fg = p.smoke }, -- string.quoted.double.json
    ["@character"] = { link = "Character" },
    ["@character.special"] = { fg = p.purple },
    ["@boolean"] = { link = "Boolean" },
    ["@number"] = { link = "Number" },
    ["@number.float"] = { link = "Float" },
    ["@type"] = { fg = p.blue, italic = true },
    ["@type.builtin"] = { fg = p.blue, italic = true },
    ["@type.definition"] = { fg = p.green, underline = true }, -- entity.name.class
    ["@attribute"] = { fg = p.green },
    ["@attribute.builtin"] = { fg = p.blue },
    ["@property"] = { fg = p.fg },
    ["@property.json"] = { fg = p.smoke },
    ["@function"] = { fg = p.green },
    ["@function.builtin"] = { fg = p.blue }, -- support.function
    ["@function.call"] = { fg = p.green },
    ["@function.macro"] = { fg = p.green },
    ["@function.method"] = { fg = p.green },
    ["@function.method.call"] = { fg = p.green },
    ["@constructor"] = { fg = p.green },
    ["@operator"] = { fg = p.red },
    ["@keyword"] = { fg = p.red, bold = true },
    ["@keyword.function"] = { fg = p.blue, italic = true }, -- storage.type (function, def)
    ["@keyword.type"] = { fg = p.blue, italic = true }, -- storage.type (class, struct, enum)
    ["@keyword.modifier"] = { fg = p.red, bold = true }, -- storage.modifier
    ["@keyword.operator"] = { fg = p.red, bold = true },
    ["@keyword.import"] = { fg = p.red, bold = true },
    ["@keyword.return"] = { fg = p.red, bold = true },
    ["@keyword.exception"] = { fg = p.red, bold = true },
    ["@keyword.conditional"] = { fg = p.red, bold = true },
    ["@keyword.repeat"] = { fg = p.red, bold = true },
    ["@keyword.directive"] = { fg = p.red },
    ["@punctuation"] = { fg = p.fg },
    ["@punctuation.delimiter"] = { fg = p.fg },
    ["@punctuation.bracket"] = { fg = p.fg },
    ["@punctuation.special"] = { fg = p.purple }, -- template expression ${ }
    ["@comment"] = { link = "Comment" },
    ["@comment.documentation"] = { link = "Comment" },
    ["@comment.error"] = { fg = p.bg, bg = p.red, bold = true },
    ["@comment.warning"] = { fg = p.bg, bg = p.orange, bold = true },
    ["@comment.todo"] = { fg = p.bg, bg = p.yellow, bold = true },
    ["@comment.note"] = { fg = p.bg, bg = p.blue, bold = true },
    ["@tag"] = { fg = p.red, bold = true },
    ["@tag.builtin"] = { fg = p.red, bold = true },
    ["@tag.attribute"] = { fg = p.green },
    ["@tag.delimiter"] = { fg = p.fg },
    ["@diff.plus"] = { fg = p.green },
    ["@diff.minus"] = { fg = p.red },
    ["@diff.delta"] = { fg = p.yellow },

    -- Markup (Markdown and friends)
    ["@markup.heading"] = { fg = p.green, bold = true },
    ["@markup.strong"] = { fg = p.fg, bold = true },
    ["@markup.italic"] = { fg = p.fg, italic = true },
    ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.underline"] = { underline = true },
    ["@markup.quote"] = { fg = p.dim_gray, italic = true },
    ["@markup.math"] = { fg = p.purple },
    ["@markup.link"] = { fg = p.yellow },
    ["@markup.link.label"] = { fg = p.yellow },
    ["@markup.link.url"] = { fg = p.blue, underline = true },
    ["@markup.raw"] = { fg = p.blue },
    ["@markup.list"] = { fg = p.purple },
    ["@markup.list.checked"] = { fg = p.green },
    ["@markup.list.unchecked"] = { fg = p.gray },

    -- LSP
    LspReferenceText = { bg = p.hover },
    LspReferenceRead = { bg = p.hover },
    LspReferenceWrite = { bg = p.hover, underline = true },
    LspInlayHint = { fg = p.dim_gray, italic = true },
    LspCodeLens = { fg = p.dim_gray },
    LspCodeLensSeparator = { fg = p.soot },
    LspSignatureActiveParameter = { fg = p.orange, bold = true, underline = true },
    ["@lsp.type.parameter"] = { link = "@variable.parameter" },
    ["@lsp.type.property"] = { link = "@property" },
    ["@lsp.type.namespace"] = { link = "@module" },
    ["@lsp.type.class"] = { link = "@type" },
    ["@lsp.type.interface"] = { link = "@type" },
    ["@lsp.type.enumMember"] = { link = "@constant" },
    ["@lsp.mod.deprecated"] = { strikethrough = true },
    ["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
    ["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },

    -- Diagnostics (warnings use the accent, as editorWarning.foreground does)
    DiagnosticError = { fg = p.red },
    DiagnosticWarn = { fg = p.orange },
    DiagnosticInfo = { fg = p.blue },
    DiagnosticHint = { fg = p.yellow }, -- editorHint.foreground
    DiagnosticOk = { fg = p.green },
    DiagnosticUnderlineError = { sp = p.red, undercurl = true },
    DiagnosticUnderlineWarn = { sp = p.orange, undercurl = true },
    DiagnosticUnderlineInfo = { sp = p.blue, undercurl = true },
    DiagnosticUnderlineHint = { sp = p.yellow, undercurl = true },
    DiagnosticUnderlineOk = { sp = p.green, undercurl = true },
    DiagnosticUnnecessary = { fg = p.dim_gray },
    DiagnosticDeprecated = { strikethrough = true },

    -- Diff
    DiffAdd = { bg = p.diff_add },
    DiffDelete = { bg = p.diff_delete },
    DiffChange = { bg = p.diff_change },
    DiffText = { bg = p.diff_text, bold = true },
    diffAdded = { fg = p.green },
    diffRemoved = { fg = p.red },
    diffChanged = { fg = p.yellow },
    diffFile = { fg = p.khaki, bold = true },
    diffLine = { fg = p.khaki },
    diffIndexLine = { fg = p.khaki },

    -- Plugins used by this LazyVim setup. Their other groups link to the ones above.
    -- NonText is the dim text color for most snacks.nvim and noice.nvim labels, so it stays readable (gray, not soot).
    GitSignsAdd = { fg = p.green },
    GitSignsChange = { fg = p.yellow },
    GitSignsDelete = { fg = p.red },
    BlinkCmpMenuBorder = { fg = p.orange, bg = p.bg }, -- editorSuggestWidget.border
    BlinkCmpDocBorder = { fg = p.border, bg = p.bg },
    BlinkCmpSignatureHelpBorder = { fg = p.border, bg = p.bg },
    BlinkCmpLabelMatch = { fg = p.yellow, bold = true },
    BlinkCmpGhostText = { fg = p.dim_gray },
    FlashBackdrop = { fg = p.dim_gray },
    FlashLabel = { fg = p.bg, bg = p.orange, bold = true },
    SnacksIndent = { fg = p.soot },
    SnacksIndentScope = { fg = p.charcoal }, -- editorIndentGuide.activeBackground
    SnacksPickerMatch = { fg = p.yellow, bold = true },
    SnacksPickerDir = { fg = p.gray },
    SnacksDashboardHeader = { fg = p.orange },
    SnacksDashboardKey = { fg = p.orange, bold = true },
    SnacksDashboardIcon = { fg = p.orange },
    SnacksDashboardDesc = { fg = p.fg },
    SnacksDashboardFooter = { fg = p.dim_gray },
    WhichKeyBorder = { fg = p.border, bg = p.bg },
    WhichKeyGroup = { fg = p.orange },
    NoiceCmdlinePopupBorder = { fg = p.border, bg = p.bg },
    NoiceCmdlineIcon = { fg = p.orange },
    TodoBgTODO = { fg = p.bg, bg = p.yellow, bold = true },
    TodoFgTODO = { fg = p.yellow },
    BufferLineIndicatorSelected = { fg = p.orange },
  }
end

function M.load()
  local p = require("monokai-charcoal-ember.palette")

  if vim.g.colors_name then
    vim.cmd("highlight clear")
  end
  vim.o.termguicolors = true
  -- This is a dark scheme. Only set 'background' when it differs:
  -- an explicit set would stop Neovim from tracking the terminal's light/dark background.
  if vim.o.background ~= "dark" then
    vim.o.background = "dark"
  end
  vim.g.colors_name = "monokai-charcoal-ember"

  for name, spec in pairs(M.groups(p)) do
    vim.api.nvim_set_hl(0, name, spec)
  end

  -- :terminal uses the same 16 colors as the Ghostty theme (bright colors repeat the normal ones).
  for i, color in ipairs(p.terminal) do
    vim.g["terminal_color_" .. (i - 1)] = color
    vim.g["terminal_color_" .. (i + 7)] = color
  end
end

return M
