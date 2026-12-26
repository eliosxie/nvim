return {
  'MeanderingProgrammer/render-markdown.nvim',
  ft = { 'markdown', 'markdown.mdx' },
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'nvim-tree/nvim-web-devicons',
  },
  ---@module 'render-markdown'
  ---@type render.md.UserConfig
  opts = {
    completions = { lsp = { enabled = true } }, -- enable completion for markdown files
    code = {
      style = 'language',
      language_border = '',
      language_icon = false,
    },
    heading = { backgrounds = {} },
    overrides = {
      buftype = {
        nofile = {
          anti_conceal = { enabled = false },
        },
      },
      preview = {
        anti_conceal = { enabled = false },
      },
    },
  },
}
