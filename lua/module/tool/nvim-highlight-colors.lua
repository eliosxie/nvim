return {
  'brenoprata10/nvim-highlight-colors',
  name = 'highlight-colors.nvim',
  ft = {
    'css',
    'scss',
    'less',
    'html',
    'vue',
    'astro',
    'svelte',
    'javascriptreact',
    'typescriptreact',
    'lua',
  },
  main = 'nvim-highlight-colors',
  opts = {
    exclude_filetypes = { 'bigfile' },
    custom_colors = {
      { label = '%-%-theme%-primary%-color', color = '#0f1219' },
      { label = '%-%-theme%-secondary%-color', color = '#5a5d64' },
    },
  },
}
