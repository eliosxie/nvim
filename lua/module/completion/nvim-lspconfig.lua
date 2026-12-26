return {
  'neovim/nvim-lspconfig',
  -- Load on the first filetype other than bigfile.
  event = { { event = 'FileType', pattern = [[\(bigfile$\)\@!*]] } },
  dependencies = { 'saghen/blink.cmp' },
  config = function()
    vim.diagnostic.config({
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = ' ',
          [vim.diagnostic.severity.WARN] = ' ',
          [vim.diagnostic.severity.INFO] = ' ',
          [vim.diagnostic.severity.HINT] = '󰌵 ',
        },
      },
      update_in_insert = false,
      underline = true,
      severity_sort = true,
      virtual_text = {
        source = true,
      },
    })

    vim.lsp.config('gopls', {
      settings = {
        gopls = {
          usePlaceholders = true,
          buildFlags = { '-tags=integration' },
        },
      },
    })

    vim.lsp.config('lua_ls', {
      settings = {
        Lua = {
          runtime = { version = 'LuaJIT' },
          workspace = {
            checkThirdParty = false,
            library = { vim.env.VIMRUNTIME },
          },
          telemetry = { enable = false },
        },
      },
    })

    vim.lsp.config('rust_analyzer', {
      settings = {
        ['rust-analyzer'] = {
          reportMissingImports = true,
          imports = {
            granularity = {
              group = 'module',
            },
            prefix = 'self',
          },
          cargo = {
            features = 'all',
            buildScripts = {
              enable = true,
            },
          },
          procMacro = {
            enable = true,
          },
          typing = {
            autoClosingAngleBrackets = {
              enable = true,
            },
          },
        },
      },
    })

    vim.lsp.config('clangd', {
      cmd = {
        'clangd',
        '--background-index',
        '--clang-tidy',
        '--header-insertion=iwyu',
      },
    })

    vim.lsp.config('vtsls', {
      -- VS Code context keys have no effect in Neovim.
      commands = { setContext = function() end },
      filetypes = {
        'typescript',
        'javascript',
        'javascriptreact',
        'typescriptreact',
        'vue',
        'astro',
      },
      before_init = function(_, config)
        local root = config.root_dir or vim.fn.getcwd()
        local vue = vim.uv.fs_realpath(vim.fn.exepath('vue-language-server'))
        local plugins = {
          {
            name = '@vue/typescript-plugin',
            location = vue and vim.fs.dirname(vim.fs.dirname(vue)) or root,
            languages = { 'vue' },
            configNamespace = 'typescript',
            enableForWorkspaceTypeScriptVersions = true,
          },
          {
            name = '@astrojs/ts-plugin',
            location = vim.fs.joinpath(root, 'node_modules/@astrojs/ts-plugin'),
            languages = { 'astro' },
            configNamespace = 'typescript',
          },
        }
        config.settings = vim.tbl_deep_extend('force', config.settings or {}, {
          vtsls = { tsserver = { globalPlugins = plugins } },
        })
      end,
    })

    -- Prefer project-local tools, including those hoisted to a workspace.
    local function node_root(buf, bin)
      local dir = vim.fs.root(buf, 'node_modules/.bin/' .. bin)
      if dir and vim.fn.executable(dir .. '/' .. bin) == 1 then
        return vim.fs.dirname(vim.fs.dirname(dir))
      end
    end

    local oxlint_root = vim.lsp.config.oxlint.root_dir
    local eslint_root = vim.lsp.config.eslint.root_dir
    local function ox_project(buf)
      local root
      oxlint_root(buf, function(dir)
        root = dir
      end)
      if not root then
        return
      end
      return node_root(buf, 'oxlint')
        or node_root(buf, 'vp')
        or (vim.fn.executable('oxlint') == 1 and root or nil)
    end

    vim.lsp.config('oxlint', {
      root_dir = function(buf, on_dir)
        local root = ox_project(buf)
        if root then
          on_dir(root)
        end
      end,
    })

    vim.lsp.config('eslint', {
      root_dir = function(buf, on_dir)
        if ox_project(buf) then
          return
        end
        eslint_root(buf, function(root)
          local dir = node_root(buf, 'vscode-eslint-language-server')
          if dir or vim.fn.executable('vscode-eslint-language-server') == 1 then
            on_dir(dir or root)
          end
        end)
      end,
      settings = {
        format = false,
        workingDirectory = { mode = 'auto' },
      },
    })
    vim.lsp.config('sourcekit', {
      capabilities = {
        workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
      },
    })

    local servers = {
      'gopls',
      'lua_ls',
      'rust_analyzer',
      'clangd',
      'jdtls',
      'pyright',
      'ruff',
      'phpantom_lsp',
      'sourcekit',
      'bashls',
      'vtsls',
      'vue_ls',
      'lemminx',
      'taplo',
      'buf_ls',
      'graphql',
      'yang_lsp',
      'marksman',
      'sqls',
    }

    local node_servers = {
      astro = 'astro-ls',
      cssls = 'vscode-css-language-server',
      html = 'vscode-html-language-server',
      jsonls = 'vscode-json-language-server',
      yamlls = 'yaml-language-server',
    }
    vim.list_extend(servers, vim.tbl_keys(node_servers))
    vim.list_extend(servers, { 'oxlint', 'eslint' })

    -- Probe PATH only once per relevant server. A miss can be slow on WSL.
    local pending = {}
    for _, name in ipairs(servers) do
      for _, ft in ipairs(vim.lsp.config[name].filetypes) do
        pending[ft] = pending[ft] or {}
        table.insert(pending[ft], name)
      end
    end

    local function available(name)
      local bin = node_servers[name]
      if bin then
        if vim.fn.executable(bin) == 0 then
          vim.lsp.config(name, {
            root_dir = function(buf, on_dir)
              local root = node_root(buf, bin)
              if root then
                on_dir(root)
              end
            end,
          })
        end
        return true
      end
      if name == 'jdtls' then
        return vim.fn.executable('jdtls') == 1
      end
      local cmd = vim.lsp.config[name].cmd
      return type(cmd) == 'function' or vim.fn.executable(cmd[1]) == 1
    end

    local checked = {}
    vim.api.nvim_create_autocmd('FileType', {
      pattern = vim.tbl_keys(pending),
      callback = function(event)
        local enable = {}
        for _, name in ipairs(pending[event.match] or {}) do
          if not checked[name] then
            checked[name] = true
            if available(name) then
              table.insert(enable, name)
            end
          end
        end
        pending[event.match] = nil
        if #enable > 0 then
          vim.lsp.enable(enable)
        end
      end,
    })
  end,
}
