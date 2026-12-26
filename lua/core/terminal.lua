local buf, win

local function layout()
  local width = math.max(1, math.floor(vim.o.columns * 0.8))
  local height = math.max(1, math.floor(vim.o.lines * 0.8))
  return {
    relative = 'editor',
    border = 'rounded',
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width - 2) / 2),
    row = math.floor((vim.o.lines - height - 2) / 2),
  }
end

vim.api.nvim_create_autocmd('VimResized', {
  callback = function()
    if win and vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_set_config(win, layout())
    end
  end,
})

local function toggle()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_hide(win)
    return
  end

  local new = not buf or not vim.api.nvim_buf_is_valid(buf)
  if new then
    buf = vim.api.nvim_create_buf(false, true)
  end
  local opts = layout()
  opts.style = 'minimal'
  win = vim.api.nvim_open_win(buf, true, opts)
  vim.wo[win].winblend = 0
  if new then
    vim.fn.jobstart(vim.o.shell, { term = true })
    vim.api.nvim_create_autocmd('TermClose', {
      buf = buf,
      once = true,
      callback = function(event)
        vim.schedule(function()
          if vim.api.nvim_buf_is_valid(event.buf) then
            vim.api.nvim_buf_delete(event.buf, { force = true })
          end
        end)
      end,
    })
  end
  vim.cmd.startinsert()
end

vim.api.nvim_create_user_command('ToggleTerm', toggle, {})
vim.keymap.set({ 'n', 'i', 't' }, '<D-d>', toggle, { desc = 'Toggle terminal' })
