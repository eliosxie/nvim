return {
  'saghen/blink.cmp',
  event = { 'InsertEnter', 'CmdlineEnter' },
  cmd = 'BlinkCmp',
  dependencies = {
    'saghen/blink.lib',
    'fang2hou/blink-copilot',
    'rafamadriz/friendly-snippets',
  },
  build = function()
    if vim.fn.executable('cargo') == 1 then
      require('blink.cmp').build():pwait()
    end
  end,
  opts = {
    fuzzy = { implementation = 'prefer_rust' },
    keymap = {
      preset = 'default',
      ['<CR>'] = { 'select_and_accept', 'fallback' },
      ['<C-e>'] = { 'hide', 'fallback' },
      ['<Tab>'] = {
        'select_next',
        'snippet_forward',
        function(cmp)
          local col = vim.api.nvim_win_get_cursor(0)[2]
          if vim.api.nvim_get_current_line():sub(1, col):match('%S$') then
            return cmp.show()
          end
        end,
        'fallback',
      },
    },
    completion = {
      menu = { border = 'rounded' },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 80,
        window = { border = 'rounded' },
      },
    },
    cmdline = { completion = { menu = { auto_show = true } } },
    sources = {
      default = { 'copilot', 'lsp', 'path', 'snippets', 'buffer' },
      providers = {
        buffer = {
          opts = {
            get_bufnrs = function()
              return vim
                .iter(vim.api.nvim_list_wins())
                :map(vim.api.nvim_win_get_buf)
                :filter(function(buf)
                  local bo = vim.bo[buf]
                  return bo.buftype ~= 'nofile' and bo.filetype ~= 'bigfile'
                end)
                :totable()
            end,
            get_search_bufnrs = function()
              return vim.bo.filetype == 'bigfile' and {}
                or { vim.api.nvim_get_current_buf() }
            end,
          },
        },
        copilot = {
          name = 'Copilot',
          module = 'blink-copilot',
          async = true,
          score_offset = 100,
        },
        snippets = {
          opts = {
            search_paths = { vim.fn.stdpath('config') .. '/lua/snippets' },
          },
        },
      },
    },
  },
}
