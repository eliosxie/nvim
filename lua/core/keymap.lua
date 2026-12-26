vim.g.mapleader = ' '

local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
end

map('n', '<Space>', '<Nop>')
map('n', '<Esc>', '<cmd>nohlsearch<CR>', 'Clear search highlighting')
for _, key in ipairs({ 'h', 'j', 'k', 'l' }) do
  map('n', '<C-' .. key .. '>', '<C-w>' .. key)
end
map('n', 's', '<Nop>')
map('n', 'sv', '<cmd>vsplit<CR>', 'Split vertically')
map('n', 'sh', '<cmd>split<CR>', 'Split horizontally')
map('n', 'sc', '<C-w>c', 'Close window')
map('n', 'ss', '<C-w>=', 'Equalize windows')

-- Move by display line, but keep numbered motions such as 5j linewise.
for _, key in ipairs({ 'j', 'k' }) do
  vim.keymap.set({ 'n', 'x' }, key, function()
    return vim.v.count == 0 and 'g' .. key or key
  end, { expr = true, silent = true })
end

for _, key in ipairs({ '<Up>', '<Down>', '<Left>', '<Right>' }) do
  map('n', key, '<Nop>')
end

map('i', '<C-;>', '<Nop>')
map('i', '<C-h>', '<BS>')
map('i', '<C-e>', '<End>')
map('i', '<C-a>', '<Home>')
map('i', '<C-f>', '<Right>')
map('i', '<C-b>', '<Left>')
map('i', '<C-d>', '<Del>')
map('i', '<C-p>', '<Up>')
map('i', '<C-n>', '<Down>')

-- Keep LSP keys local so built-in motions still work in other buffers.
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(event)
    local function bind(key, action, desc)
      vim.keymap.set('n', key, action, { buf = event.buf, desc = desc })
    end
    bind('K', vim.lsp.buf.hover, 'Hover documentation')
    bind('gD', vim.lsp.buf.definition, 'Go to definition')
    bind('gh', '<cmd>Telescope lsp_references<CR>', 'Find references')
    bind('gd', function()
      vim.lsp.buf.definition({
        on_list = function(list)
          if #list.items == 1 then
            vim.lsp.util.preview_location(list.items[1].user_data)
          else
            vim.fn.setqflist({}, ' ', list)
            vim.cmd.copen()
          end
        end,
      })
    end, 'Preview definition')
  end,
})

for key, count in pairs({ gs = 1, gS = -1, ge = 1, gE = -1 }) do
  local errors = key:lower() == 'ge'
  map(
    'n',
    key,
    function()
      vim.diagnostic.jump({
        count = count,
        severity = errors and vim.diagnostic.severity.ERROR or nil,
        float = true,
      })
    end,
    (count == 1 and 'Next ' or 'Previous ')
      .. (errors and 'error' or 'diagnostic')
  )
end
