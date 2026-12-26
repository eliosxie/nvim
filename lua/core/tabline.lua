local api = vim.api
local fn = vim.fn

local devicons
local icon_hl_cache = {}
local last_center_buf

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

local function escape(text)
  return (text:gsub('%%', '%%%%'))
end

local function icon_hl(base_hl, color)
  local hex = color:gsub('^#', '')
  local name = 'TblIcon_' .. base_hl .. '_' .. hex
  if icon_hl_cache[name] then
    return name
  end
  local base = api.nvim_get_hl(0, { name = base_hl, link = false })
  api.nvim_set_hl(0, name, { fg = color, bg = base.bg })
  icon_hl_cache[name] = true
  return name
end

api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    icon_hl_cache = {}
  end,
})

_G.CoreTablineSelect = function(buf)
  if api.nvim_buf_is_valid(buf) then
    api.nvim_set_current_buf(buf)
  end
end

local function extend_label(full, label)
  local pattern = '[^/]+/' .. vim.pesc(label) .. '$'
  return full:match(pattern) or label
end

local function collect_tabs()
  local cur_buf = api.nvim_get_current_buf()
  local tabs = {}
  for _, buf in ipairs(api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      local name = vim.fs.normalize(api.nvim_buf_get_name(buf))
      local label
      local tail = ''
      if name ~= '' then
        tail = fn.fnamemodify(name, ':t')
        if tail == '' then
          tail = fn.fnamemodify(name, ':h:t')
        end
        label = tail
      else
        local bt = vim.bo[buf].buftype
        label = (bt == 'nofile' or bt == 'acwrite') and '[Scratch]'
          or '[No Name]'
      end
      tabs[#tabs + 1] = {
        buf = buf,
        name = name,
        tail = tail,
        label = label,
        current = buf == cur_buf,
        visible = buf ~= cur_buf and fn.bufwinnr(buf) > 0,
      }
    end
  end

  for _ = 1, 4 do
    local counts = {}
    for _, tab in ipairs(tabs) do
      counts[tab.label] = (counts[tab.label] or 0) + 1
    end
    local changed = false
    for _, tab in ipairs(tabs) do
      if counts[tab.label] > 1 and tab.name ~= '' then
        local extended = extend_label(tab.name, tab.label)
        if extended ~= tab.label then
          tab.label = extended
          changed = true
        end
      end
    end
    if not changed then
      break
    end
  end

  return tabs
end

local function format_tab(tab, icons)
  local base, mod_hl, ro_hl, prefix, plain_prefix
  if tab.current then
    base = 'TblCurrent'
    mod_hl = 'TblCurrentMod'
    ro_hl = 'TblCurrentRo'
    prefix = '%#TblCurrentBar#▎' .. '%#' .. base .. '# '
    plain_prefix = '▎ '
  elseif tab.visible then
    base = 'TblVisible'
    mod_hl = 'TblVisibleMod'
    ro_hl = 'TblVisibleRo'
    prefix = '%#' .. base .. '#  '
    plain_prefix = '  '
  else
    base = 'TblHidden'
    mod_hl = 'TblHiddenMod'
    ro_hl = 'TblHiddenRo'
    prefix = '%#' .. base .. '#  '
    plain_prefix = '  '
  end

  local icon_str = ''
  local plain_icon = ''
  if icons and tab.tail ~= '' then
    local icon, color = icons.get_icon_color(tab.tail, nil, { default = true })
    if icon and icon ~= '' then
      local hl = color and icon_hl(base, color) or base
      icon_str = '%#' .. hl .. '#' .. escape(icon) .. ' '
      plain_icon = icon .. ' '
    end
  end

  local suffix = '%#' .. base .. '# '
  local plain_suffix = ' '
  if vim.bo[tab.buf].modified then
    suffix = ' %#' .. mod_hl .. '#● '
    plain_suffix = ' ● '
  elseif vim.bo[tab.buf].readonly then
    suffix = ' %#' .. ro_hl .. '#󰌾 '
    plain_suffix = ' 󰌾 '
  end

  local click = '%' .. tab.buf .. '@v:lua.CoreTablineSelect@'
  tab.str = click
    .. prefix
    .. icon_str
    .. '%#'
    .. base
    .. '#'
    .. escape(tab.label)
    .. suffix
  tab.width =
    api.nvim_strwidth(plain_prefix .. plain_icon .. tab.label .. plain_suffix)
end

local function fit_range(tabs, anchor, avail)
  local total = 0
  for i, tab in ipairs(tabs) do
    total = total + tab.width
    if i < #tabs and not tab.current and not tabs[i + 1].current then
      total = total + 1
    end
  end
  if total <= avail then
    return 1, #tabs, false, false
  end

  local budget = math.max(tabs[anchor].width, avail - 6)
  local left = anchor
  local right = anchor
  local used = tabs[anchor].width
  local expand_right = true

  while left > 1 or right < #tabs do
    local added = false
    if expand_right and right < #tabs then
      local sep = (not tabs[right].current and not tabs[right + 1].current)
          and 1
        or 0
      local w = tabs[right + 1].width + sep
      if used + w <= budget then
        right = right + 1
        used = used + w
        added = true
      end
    elseif left > 1 then
      local sep = (not tabs[left - 1].current and not tabs[left].current) and 1
        or 0
      local w = tabs[left - 1].width + sep
      if used + w <= budget then
        left = left - 1
        used = used + w
        added = true
      end
    end

    if not added then
      if expand_right and left > 1 then
        local sep = (not tabs[left - 1].current and not tabs[left].current)
            and 1
          or 0
        local w = tabs[left - 1].width + sep
        if used + w <= budget then
          left = left - 1
          used = used + w
          added = true
        end
      elseif not expand_right and right < #tabs then
        local sep = (not tabs[right].current and not tabs[right + 1].current)
            and 1
          or 0
        local w = tabs[right + 1].width + sep
        if used + w <= budget then
          right = right + 1
          used = used + w
          added = true
        end
      end
    end

    if not added then
      break
    end
    expand_right = not expand_right
  end

  return left, right, left > 1, right < #tabs
end

local M = {}

function M.render()
  local tabs = collect_tabs()
  local n_pages = fn.tabpagenr('$')
  local tabpage_str = n_pages > 1
      and string.format(' Tab %d/%d ', fn.tabpagenr(), n_pages)
    or ''
  local tail = tabpage_str ~= ''
      and ('%X%#TblFill#%=' .. '%#TblTabpage#' .. tabpage_str)
    or '%X%#TblFill#'

  if #tabs == 0 then
    return tail
  end

  local icons = get_devicons()
  local anchor
  for i, tab in ipairs(tabs) do
    format_tab(tab, icons)
    if tab.current then
      anchor = i
      last_center_buf = tab.buf
    elseif not anchor and tab.buf == last_center_buf then
      anchor = i
    end
  end
  anchor = anchor or 1

  local avail = math.max(1, vim.o.columns - api.nvim_strwidth(tabpage_str))
  local left, right, trunc_left, trunc_right = fit_range(tabs, anchor, avail)

  local parts = {}
  if trunc_left then
    parts[#parts + 1] = '%#TblTrunc# ← '
  end
  for i = left, right do
    if i > left and not tabs[i - 1].current and not tabs[i].current then
      parts[#parts + 1] = '%#TblSep#│'
    end
    parts[#parts + 1] = tabs[i].str
  end
  if trunc_right then
    parts[#parts + 1] = '%#TblTrunc# → '
  end
  parts[#parts + 1] = tail
  return table.concat(parts)
end

vim.opt.tabline = "%!v:lua.require'core.tabline'.render()"
return M
