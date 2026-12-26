local api = vim.api
local fn = vim.fn

local diag_items = {
  { vim.diagnostic.severity.ERROR, 'StlDiagError', ' ' },
  { vim.diagnostic.severity.WARN, 'StlDiagWarn', ' ' },
  { vim.diagnostic.severity.INFO, 'StlDiagInfo', ' ' },
  { vim.diagnostic.severity.HINT, 'StlDiagHint', '󰌵 ' },
}

local function update_diag(buf)
  if not api.nvim_buf_is_valid(buf) then
    return
  end
  local counts = vim.diagnostic.count(buf)
  local parts = {}
  for _, item in ipairs(diag_items) do
    local n = counts[item[1]]
    if n and n > 0 then
      parts[#parts + 1] = '%#' .. item[2] .. '#' .. item[3] .. n
    end
  end
  vim.b[buf].stl_diag = table.concat(parts, ' ')
end

-- Cache LSP names and diagnostics on events, not on every cursor movement.
api.nvim_create_autocmd({ 'LspAttach', 'LspDetach' }, {
  callback = function(event)
    local names = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf })) do
      if event.event ~= 'LspDetach' or client.id ~= event.data.client_id then
        names[#names + 1] = client.name
      end
    end
    vim.b[event.buf].lsp_names = table.concat(names, ', ')
    if event.event == 'LspDetach' then
      vim.schedule(function()
        update_diag(event.buf)
      end)
    end
  end,
})

api.nvim_create_autocmd('DiagnosticChanged', {
  callback = function(event)
    update_diag(event.buf)
  end,
})

local devicons
local icon_hl_cache = {}

local function get_devicons()
  if devicons ~= nil then
    return devicons or nil
  end
  if not package.loaded.lazy then
    return nil
  end
  local ok, mod = pcall(require, 'nvim-web-devicons')
  devicons = ok and mod or false
  return devicons or nil
end

local function icon_hl(color)
  local hex = color:gsub('^#', '')
  local name = 'StlIcon_' .. hex
  if icon_hl_cache[name] then
    return name
  end
  local base = api.nvim_get_hl(0, { name = 'StatusLine', link = false })
  api.nvim_set_hl(0, name, { fg = color, bg = base.bg })
  icon_hl_cache[name] = true
  return name
end

api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    icon_hl_cache = {}
  end,
})

local function escape(text)
  return (text:gsub('%%', '%%%%'))
end

local function clip(text, max_len)
  if fn.strchars(text) <= max_len then
    return text
  end
  return fn.strcharpart(text, 0, max_len - 1) .. '…'
end

local modes = {
  n = { 'Normal', 'NORMAL' },
  i = { 'Insert', 'INSERT' },
  v = { 'Visual', 'VISUAL' },
  V = { 'Visual', 'V-LINE' },
  ['\22'] = { 'Visual', 'V-BLOCK' },
  s = { 'Visual', 'SELECT' },
  S = { 'Visual', 'SELECT' },
  c = { 'Command', 'COMMAND' },
  R = { 'Replace', 'REPLACE' },
  t = { 'Terminal', 'TERMINAL' },
}

-- Keep badge width fixed so file/git/diagnostics never shift on mode changes.
local mode_width = 8
for _, mode in pairs(modes) do
  local label = mode[2]
  local pad = mode_width - #label
  local left = math.floor(pad / 2)
  mode[2] = (' '):rep(left + 1) .. label .. (' '):rep(pad - left + 1)
  mode[3] = ' ' .. label:sub(1, 1) .. ' '
end

local sep = '%#StlSep# │ '

local function file_section(buf, bo)
  local ft = bo.filetype
  if ft == 'NvimTree' then
    return '%#StlMuted# %#StlFile#NvimTree'
  end
  if bo.buftype == 'terminal' then
    return '%#StlGit# %#StlFile#Terminal'
  end

  local raw_name = api.nvim_buf_get_name(buf)
  local tail = raw_name ~= '' and fn.fnamemodify(raw_name, ':t') or ''
  local display = tail ~= '' and escape(tail) or '[No Name]'

  local icon_str = ''
  local icons = get_devicons()
  if icons and tail ~= '' then
    local icon, color = icons.get_icon_color(tail, nil, { default = true })
    if icon and icon ~= '' then
      local hl = color and icon_hl(color) or 'StlMuted'
      icon_str = '%#' .. hl .. '#' .. escape(icon) .. ' '
    end
  end

  local flags = ''
  if bo.modified then
    flags = flags .. ' %#StlChanged#●'
  end
  if bo.readonly then
    flags = flags .. ' %#StlReadonly#󰌾'
  end
  return icon_str .. '%<%#StlFile#' .. display .. flags
end

local function git_section(b, show_diff)
  local head = b.gitsigns_head
  if not head or head == '' then
    return ''
  end
  local out = '%#StlGit# ' .. escape(clip(head, 22))
  if not show_diff then
    return out
  end
  local dict = b.gitsigns_status_dict
  if not dict then
    return out
  end
  local diffs = {}
  if dict.added and dict.added > 0 then
    diffs[#diffs + 1] = '%#StlGitAdd#+' .. dict.added
  end
  if dict.changed and dict.changed > 0 then
    diffs[#diffs + 1] = '%#StlGitChange#~' .. dict.changed
  end
  if dict.removed and dict.removed > 0 then
    diffs[#diffs + 1] = '%#StlGitDelete#-' .. dict.removed
  end
  if #diffs > 0 then
    out = out .. ' ' .. table.concat(diffs, ' ')
  end
  return out
end

local M = {}

function M.render()
  local win = vim.g.statusline_winid
  local buf = api.nvim_win_get_buf(win)
  local bo = vim.bo[buf]

  if win ~= api.nvim_get_current_win() then
    local ft = bo.filetype
    local name
    if ft == 'NvimTree' then
      name = 'NvimTree'
    elseif bo.buftype == 'terminal' then
      name = 'Terminal'
    else
      local raw = api.nvim_buf_get_name(buf)
      local tail = raw ~= '' and fn.fnamemodify(raw, ':t') or ''
      name = tail ~= '' and escape(tail) or '[No Name]'
    end
    return '%#StatusLineNC# '
      .. name
      .. (bo.modified and ' ●' or '')
      .. '%= %l:%-2v '
  end

  local b = vim.b[buf]
  local width = api.nvim_win_get_width(win)
  local m = fn.mode()
  local mode = modes[m] or modes[m:sub(1, 1)] or modes.n
  local mode_name = width < 55 and mode[3] or mode[2]

  local left = { file_section(buf, bo) }
  if width >= 75 then
    local git = git_section(b, width >= 105)
    if git ~= '' then
      left[#left + 1] = git
    end
  end
  if width >= 55 and b.stl_diag and b.stl_diag ~= '' then
    left[#left + 1] = b.stl_diag
  end

  local right = {}
  if width >= 105 and b.lsp_names and b.lsp_names ~= '' then
    right[#right + 1] = '%#StlMuted#󰒋 ' .. escape(clip(b.lsp_names, 24))
  end
  if width >= 70 and bo.filetype ~= '' then
    right[#right + 1] = '%#StlType#' .. escape(bo.filetype)
  end

  local right_meta = #right > 0 and (table.concat(right, sep) .. ' ') or ''
  local progress = width >= 85 and '%#StlMeta# %P ' or ''

  return '%#Stl'
    .. mode[1]
    .. '#'
    .. mode_name
    .. '%#StatusLine# '
    .. table.concat(left, sep)
    .. '%#StatusLine#%='
    .. right_meta
    .. progress
    .. '%#StlPosition# %l:%-2v '
end

vim.opt.statusline = "%!v:lua.require'core.statusline'.render()"
return M
