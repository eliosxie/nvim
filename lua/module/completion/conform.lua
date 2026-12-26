return {
  'stevearc/conform.nvim',
  event = 'BufWritePre',
  cmd = { 'Format', 'ConformInfo' },
  config = function()
    local conform = require('conform')
    local prettier = { 'prettierd', 'prettier', stop_after_first = true }
    local function web(buf)
      local ft = vim.bo[buf].filetype
      if vim.api.nvim_buf_get_name(buf):match('%.wxss$') then
        return {}
      end
      local ox = conform.get_formatter_info('oxfmt', buf)
      if ox.available then
        local explicit = vim.fs.root(buf, {
          '.oxfmtrc.json',
          '.oxfmtrc.jsonc',
          'oxfmt.config.ts',
          'oxfmt.config.mts',
        })
        local prettier_root = conform.get_formatter_info('prettier', buf).cwd
        local local_prettier = vim.fs.root(buf, 'node_modules/.bin/prettier')
        if explicit or (not prettier_root and not local_prettier) then
          return { 'oxfmt' }
        end
      end
      if
        ft == 'astro'
        and not vim.fs.root(buf, 'node_modules/prettier-plugin-astro')
      then
        return {}
      end
      if vim.fs.root(buf, 'node_modules/.bin/prettier') then
        return { 'prettier' }
      end
      if ft == 'yaml' then
        return { 'yamlfmt', 'prettierd', 'prettier', stop_after_first = true }
      end
      return prettier
    end
    local formatters = {
      lua = { 'stylua' },
      go = { 'golines', 'gofumpt', 'gofmt', stop_after_first = true },
      rust = { 'rustfmt' },
      toml = { 'taplo' },
      yaml = web,
      proto = { 'buf' },
      python = function(buf)
        if conform.get_formatter_info('ruff_format', buf).available then
          return { 'ruff_format' }
        end
        if conform.get_formatter_info('black', buf).available then
          return { 'isort', 'black' }
        end
        return {}
      end,
      java = { 'google-java-format' },
      swift = { 'swift_format', 'swiftformat', stop_after_first = true },
      sh = { 'shfmt' },
      bash = { 'shfmt' },
      php = { 'php_cs_fixer', 'phpcbf', stop_after_first = true },
      xml = { 'xmlformat' },
      sql = { 'sql_formatter' },
      astro = web,
    }
    for _, ft in ipairs({
      'javascript',
      'typescript',
      'javascriptreact',
      'typescriptreact',
      'vue',
      'css',
      'scss',
      'less',
      'html',
      'json',
      'jsonc',
      'markdown',
      'graphql',
      'json5',
    }) do
      formatters[ft] = web
    end
    for _, ft in ipairs({ 'c', 'cpp', 'objc', 'objcpp', 'cuda' }) do
      formatters[ft] = { 'clang-format' }
    end

    -- Pick one LSP when several clients offer document formatting.
    local function options(buf)
      local preferred = { vue = 'vue_ls', astro = 'astro' }
      local clients = vim.lsp.get_clients({
        bufnr = buf,
        method = 'textDocument/formatting',
      })
      local selected
      for _, client in ipairs(clients) do
        if client.name == preferred[vim.bo[buf].filetype] then
          selected = client
          break
        end
        if
          client.name ~= 'eslint' and (not selected or client.id < selected.id)
        then
          selected = client
        end
      end
      return {
        bufnr = buf,
        id = selected and selected.id,
        filter = function(client)
          return client.name ~= 'eslint'
        end,
        timeout_ms = 3000,
      }
    end

    conform.setup({
      formatters_by_ft = formatters,
      default_format_opts = { lsp_format = 'fallback' },
      format_on_save = function(buf)
        if vim.bo[buf].filetype ~= 'bigfile' then
          return options(buf)
        end
      end,
      formatters = {
        golines = {
          condition = function()
            return vim.fn.executable('gofumpt') == 1
          end,
          args = { '--base-formatter=gofumpt' },
        },
        ['google-java-format'] = { args = { '--aosp', '-' } },
      },
    })

    vim.api.nvim_create_user_command('Format', function()
      local ran = conform.format(options(vim.api.nvim_get_current_buf()))
      if not ran then
        vim.notify(
          'No formatter available. See :ConformInfo',
          vim.log.levels.WARN
        )
      end
    end, { desc = 'Format with Conform or an attached LSP' })
  end,
}
