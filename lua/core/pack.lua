local path = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(path) then
  local output = vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    path,
  })
  if vim.v.shell_error ~= 0 then
    error('Failed to install lazy.nvim\n' .. output)
  end
end
vim.opt.rtp:prepend(path)

local plugins = {
  { import = 'module.completion' },
  { import = 'module.editor' },
  { import = 'module.tool' },
  { import = 'module.ui' },
}
if vim.env.KITTY_SCROLLBACK then
  plugins = { { import = 'module.ui.kanagawa' } }
end
require('lazy').setup(plugins, {
  change_detection = { enabled = false },
  rocks = { enabled = false },
  performance = {
    rtp = {
      disabled_plugins = {
        'gzip',
        'matchit',
        'matchparen',
        'netrwPlugin',
        'rplugin',
        'tarPlugin',
        'tutor',
        'zip',
      },
    },
  },
})
