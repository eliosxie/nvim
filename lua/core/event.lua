vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight yanked text',
  callback = function()
    vim.hl.hl_op({ higroup = 'IncSearch', timeout = 400 })
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Organize Go imports before formatting',
  pattern = '*.go',
  callback = function(event)
    local client = vim.lsp.get_clients({ bufnr = event.buf, name = 'gopls' })[1]
    if not client then
      return
    end

    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    params.context = { diagnostics = {}, only = { 'source.organizeImports' } }
    local response =
      client:request_sync('textDocument/codeAction', params, 1000, event.buf)
    for _, action in ipairs(response and response.result or {}) do
      if action.edit then
        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
      end
    end
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Apply lint fixes before formatting',
  pattern = {
    '*.js',
    '*.jsx',
    '*.ts',
    '*.tsx',
    '*.mjs',
    '*.cjs',
    '*.mts',
    '*.cts',
    '*.vue',
    '*.astro',
    '*.svelte',
  },
  callback = function(event)
    local ox = vim.lsp.get_clients({ bufnr = event.buf, name = 'oxlint' })[1]
    if ox then
      -- Wait for fixes before Conform reads the buffer.
      ox:request_sync('workspace/executeCommand', {
        command = 'oxc.fixAll',
        arguments = { { uri = vim.uri.from_buf(event.buf) } },
      }, 1500, event.buf)
    elseif
      vim.fn.exists(':LspEslintFixAll') == 2
      and #vim.lsp.get_clients({ bufnr = event.buf, name = 'eslint' }) > 0
    then
      vim.cmd.LspEslintFixAll()
    end
  end,
})
