local api = vim.api
local max_bytes = 2 * 1024 * 1024
local max_lines = 50000
local max_average = 16 * 1024

-- Skip loading persistent undo before reading a large file.
api.nvim_create_autocmd('BufReadPre', {
  callback = function(ev)
    -- A file may have shrunk since the previous read.
    local b, bo = vim.b[ev.buf], vim.bo[ev.buf]
    local saved = b.bigfile
    if saved then
      bo.undofile = saved.undofile
      bo.modeline = saved.modeline
      b.completion = saved.completion
      b.editorconfig = saved.editorconfig
      vim.opt_local.list = saved.list
      vim.opt_local.spell = saved.spell
      b.bigfile = nil
    end
    local stat = vim.uv.fs_stat(ev.file)
    if stat and stat.size >= max_bytes then
      b.bigfile_undo = bo.undofile
      bo.undofile = false
    end
  end,
})

-- Run before runtime/filetype.lua. Offsets avoid copying the text into Lua.
api.nvim_create_autocmd({ 'BufReadPost', 'StdinReadPost' }, {
  callback = function(ev)
    local buf = ev.buf
    local bo = vim.bo[buf]
    if bo.buftype ~= '' then
      return
    end
    local lines = api.nvim_buf_line_count(buf)
    local bytes = api.nvim_buf_get_offset(buf, lines)
    local b = vim.b[buf]
    local undo = b.bigfile_undo
    b.bigfile_undo = nil
    if
      undo == nil
      and lines < max_lines
      and bytes < max_bytes
      and bytes < lines * max_average
    then
      return
    end

    b.bigfile = {
      undofile = undo or bo.undofile,
      modeline = bo.modeline,
      completion = b.completion,
      editorconfig = b.editorconfig,
      list = vim.wo.list,
      spell = vim.wo.spell,
    }
    b.completion = false
    b.editorconfig = false
    bo.undofile = false
    bo.modeline = false
    vim.cmd.setfiletype('bigfile')
    vim.opt_local.foldmethod = 'manual'
    vim.opt_local.list = false
    vim.opt_local.spell = false
  end,
})
