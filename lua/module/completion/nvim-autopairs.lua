return {
  'windwp/nvim-autopairs',
  lazy = true,
  event = 'InsertEnter',
  config = function()
    local npairs = require('nvim-autopairs')
    npairs.setup({
      enabled = function(buf)
        return vim.bo[buf].filetype ~= 'bigfile'
      end,
      check_ts = true,
      ts_config = {
        rust = {},
      },
    })
  end,
}
