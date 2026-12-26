return {
  'rebelot/kanagawa.nvim',
  lazy = false,
  priority = 1000,
  config = function()
    require('kanagawa').setup({
      terminalColors = false,
      colors = {
        palette = {},
        theme = {
          wave = {},
          lotus = {},
          dragon = {},
          all = {
            ui = {
              bg_gutter = 'none',
            },
          },
        },
      },
      overrides = function(colors)
        local p = colors.palette
        local function badge(bg)
          return { fg = p.sumiInk0, bg = bg, bold = true }
        end
        return {
          FloatBorder = { bg = 'none' },
          NormalFloat = { bg = 'none' },
          FloatTitle = { bg = 'none' },
          BlinkCmpMenu = { link = 'BlinkCmpDoc' },
          BlinkCmpMenuBorder = { link = 'BlinkCmpDocBorder' },
          BlinkCmpMenuSelection = { link = 'CursorLine' },
          BlinkCmpScrollBarThumb = { bg = colors.theme.ui.float.fg_border },
          BlinkCmpScrollBarGutter = { link = 'BlinkCmpDoc' },

          TblFill = { bg = p.sumiInk0 },
          TblCurrent = { fg = p.fujiWhite, bg = p.sumiInk3, bold = true },
          TblCurrentBar = { fg = p.crystalBlue, bg = p.sumiInk3 },
          TblCurrentMod = { fg = p.carpYellow, bg = p.sumiInk3 },
          TblCurrentRo = { fg = p.fujiGray, bg = p.sumiInk3 },
          TblVisible = { fg = p.oldWhite, bg = p.sumiInk2 },
          TblVisibleMod = { fg = p.carpYellow, bg = p.sumiInk2 },
          TblVisibleRo = { fg = p.fujiGray, bg = p.sumiInk2 },
          TblHidden = { fg = p.springViolet1, bg = p.sumiInk0 },
          TblHiddenMod = { fg = p.carpYellow, bg = p.sumiInk0 },
          TblHiddenRo = { fg = p.fujiGray, bg = p.sumiInk0 },
          TblSep = { fg = p.sumiInk5, bg = p.sumiInk0 },
          TblTrunc = { fg = p.crystalBlue, bg = p.sumiInk0, bold = true },
          TblTabpage = { fg = p.crystalBlue, bg = p.sumiInk4, bold = true },

          WinSeparator = { fg = p.sumiInk5 },
          StatusLine = { fg = p.fujiWhite, bg = p.sumiInk0 },
          StatusLineNC = { fg = p.fujiGray, bg = p.sumiInk1 },
          StlNormal = badge(p.crystalBlue),
          StlInsert = badge(p.springGreen),
          StlVisual = badge(p.oniViolet),
          StlReplace = badge(p.waveRed),
          StlCommand = badge(p.carpYellow),
          StlTerminal = badge(p.waveAqua2),
          StlSep = { fg = p.sumiInk5, bg = p.sumiInk0 },
          StlFile = { fg = p.fujiWhite, bg = p.sumiInk0 },
          StlChanged = { fg = p.carpYellow, bg = p.sumiInk0 },
          StlReadonly = { fg = p.waveRed, bg = p.sumiInk0 },
          StlGit = { fg = p.waveAqua2, bg = p.sumiInk0 },
          StlGitAdd = { fg = p.autumnGreen, bg = p.sumiInk0 },
          StlGitChange = { fg = p.autumnYellow, bg = p.sumiInk0 },
          StlGitDelete = { fg = p.autumnRed, bg = p.sumiInk0 },
          StlDiagError = { fg = p.peachRed, bg = p.sumiInk0 },
          StlDiagWarn = { fg = p.roninYellow, bg = p.sumiInk0 },
          StlDiagInfo = { fg = p.waveAqua2, bg = p.sumiInk0 },
          StlDiagHint = { fg = p.springBlue, bg = p.sumiInk0 },
          StlMuted = { fg = p.springViolet1, bg = p.sumiInk0 },
          StlType = { fg = p.springViolet2, bg = p.sumiInk0 },
          StlMeta = { fg = p.oldWhite, bg = p.sumiInk4 },
          StlPosition = { fg = p.fujiWhite, bg = p.sumiInk5, bold = true },
        }
      end,
    })

    vim.cmd([[colorscheme kanagawa]])
  end,
}
