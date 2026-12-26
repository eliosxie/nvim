local opt = vim.opt
local cache = vim.fn.stdpath('cache') .. '/'
for _, name in ipairs({ 'backup', 'swap', 'undo', 'view', 'spell' }) do
  vim.fn.mkdir(cache .. name, 'p')
end

-- Keep the existing undo history and store temporary files outside projects.
opt.swapfile = false
opt.undofile = true
opt.directory = cache .. 'swap//'
opt.undodir = cache .. 'undo//'
opt.backupdir = cache .. 'backup//'
opt.viewdir = cache .. 'view/'
opt.spellfile = cache .. 'spell/en.utf-8.add'
opt.backupskip:append('.vault.vim')
opt.shada = "!,'300,<50,@100,s10,h,r/tmp/,r/private/"
opt.viewoptions = 'folds,cursor,curdir,slash,unix'
opt.sessionoptions = 'curdir,help,tabpages,winsize'
opt.fileformats = 'unix,dos,mac'

-- Editing defaults. Filetype plugins and EditorConfig can override them.
opt.mouse = ''
opt.visualbell = true
opt.virtualedit = 'block'
if #vim.api.nvim_list_uis() > 0 then
  opt.clipboard = 'unnamedplus'
end
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = -1
opt.shiftround = true
opt.formatoptions = '1jcrql'
opt.textwidth = 80
opt.timeoutlen = 500
opt.ttimeoutlen = 10
opt.updatetime = 250
opt.startofline = false
opt.whichwrap = 'h,l,<,>,[,],~'
opt.jumpoptions = 'stack,clean'
opt.splitbelow = true
opt.splitright = true
opt.switchbuf = 'useopen'
opt.equalalways = false
opt.diffopt:append({ 'iwhite', 'algorithm:patience' })

-- Search and completion
opt.ignorecase = true
opt.smartcase = true
opt.infercase = true
opt.wildignorecase = true
opt.wildignore = {
  '.git',
  '.hg',
  '.svn',
  '*.pyc',
  '*.o',
  '*.out',
  '*.jpg',
  '*.jpeg',
  '*.png',
  '*.gif',
  '*.zip',
  '*.DS_Store',
  '**/node_modules/**',
  '**/bower_modules/**',
}
if vim.fn.executable('rg') == 1 then
  opt.grepformat = '%f:%l:%c:%m'
  opt.grepprg = 'rg --hidden --glob=!.git --vimgrep --smart-case --'
end
opt.completeopt = 'menu,menuone,noselect'
opt.pumheight = 15

-- Windows and display
opt.termguicolors = true
opt.showmode = false
opt.showcmd = false
opt.ruler = false
opt.shortmess:append('aIc')
opt.scrolloff = 2
opt.sidescrolloff = 5
opt.foldlevelstart = 99
opt.list = true
opt.listchars = 'tab:»·,nbsp:+,trail:·,extends:→,precedes:←'
opt.showtabline = 2
opt.winwidth = 30
opt.winminwidth = 10
opt.helpheight = 12
opt.cmdwinheight = 5
opt.laststatus = 2
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = 'yes'
opt.pumblend = 10
opt.winblend = 10
opt.winborder = 'rounded'
opt.synmaxcol = 2500
opt.wrap = false
opt.linebreak = true
opt.showbreak = '↳  '
opt.breakindentopt = 'shift:2,min:20'
opt.concealcursor = 'niv'
