return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function(plugin)
    local ts = require('nvim-treesitter')
    local site = vim.fn.stdpath('data') .. '/site'
    -- Copied query symlinks may still point to the previous machine.
    if
      (
        not vim.uv.fs_stat(site .. '/queries/vim/highlights.scm')
        or not vim.uv.fs_stat(site .. '/queries/vim/injections.scm')
      )
      and (
        vim.uv.fs_stat(site .. '/parser/vim.so')
        or vim.uv.fs_stat(plugin.dir .. '/parser/vim.so')
      )
    then
      vim.opt.rtp:prepend(plugin.dir .. '/runtime')
    end
    ts.setup({ install_dir = site })
    local languages = {
      'c',
      'lua',
      'vim',
      'vimdoc',
      'query',
      'markdown',
      'markdown_inline',
      'rust',
      'go',
      'javascript',
      'typescript',
      'css',
      'html',
      'json',
      'toml',
      'tsx',
      'yaml',
      'sql',
      'http',
      'xml',
      'graphql',
      'comment',
      'python',
      'swift',
      'java',
      'yang',
      'astro',
      'vue',
      'cpp',
      'bash',
      'php',
    }
    local installed = ts.get_installed('parsers')
    for _, lang in ipairs(languages) do
      if not vim.list_contains(installed, lang) then
        ts.install(languages)
        break
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      callback = function(event)
        if vim.bo[event.buf].buftype ~= '' then
          return
        end
        local lang = vim.treesitter.language.get_lang(event.match)
        if lang and vim.treesitter.language.add(lang) then
          vim.treesitter.start(event.buf, lang)
        end
      end,
    })
  end,
}
