-- These pure Lua libraries ship their modules at the repository root.
local function load_library(plugin)
  package.path = package.path .. ';' .. plugin.dir .. '/?.lua'
end

return {
  'rest-nvim/rest.nvim',
  ft = 'http',
  cmd = 'Rest',
  build = false,
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'nvim-neotest/nvim-nio',
    'j-hui/fidget.nvim',
    {
      'lunarmodules/lua-mimetypes',
      lazy = true,
      build = false,
      config = load_library,
    },
    {
      'manoelcampos/xml2lua',
      lazy = true,
      build = false,
      config = load_library,
    },
  },
  keys = {
    {
      'R',
      '<cmd>belowright horizontal Rest run<CR>',
      ft = 'http',
      desc = 'Run HTTP request',
    },
  },
}
