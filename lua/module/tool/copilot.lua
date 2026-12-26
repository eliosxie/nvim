return {
  'zbirenbaum/copilot.lua',
  cmd = 'Copilot',
  event = 'InsertEnter',
  config = function()
    require('copilot').setup({
      filetypes = { bigfile = false },
      suggestion = { enabled = false },
      panel = { enabled = false },
    })
  end,
}
