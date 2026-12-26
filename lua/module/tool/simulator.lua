return {
  'dimaportenko/telescope-simulators.nvim',
  cond = vim.fn.has('mac') == 1,
  lazy = true,
  dependencies = { 'nvim-telescope/telescope.nvim' },
  keys = {
    { '<Leader>fq', '<cmd>Telescope simulators run<cr>' },
  },
  config = function()
    require('simulators').setup({
      android_emulator = false,
      apple_simulator = true,
    })
  end,
}
