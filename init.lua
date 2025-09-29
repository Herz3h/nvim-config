vim.g.python3_host_prog = '/usr/bin/python3'
if vim.fn.has('macunix') == 1 then
    vim.g.python3_host_prog = '/usr/bin/python3'
end

-- General Configuration
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.number = true
vim.o.signcolumn = 'yes'
vim.o.guifont = 'Monaco:h11'
vim.o.expandtab = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.smarttab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.autoread = true
vim.o.autowrite = true
vim.o.autowriteall = true
vim.o.foldenable = true
vim.o.lazyredraw = true
vim.filetype.plugin = 'on'
-- vim.opt.iskeyword:append({'$'})
vim.lsp.set_log_level("off")


-- Theme
vim.cmd('syntax enable')
vim.o.termguicolors = true

-- Timeout
vim.o.timeout = true
vim.o.ttimeout = true
vim.o.timeoutlen = 500

-- POLYGLOT
-- vim.g.polyglot_disabled = { "twig" }



local plugins = {
    -- THEMES
    {
        "scottmckendry/cyberdream.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd("colorscheme cyberdream")
        end,
    },

    -- TPOPE
    { 'tpope/vim-abolish' },
    { 'tpope/vim-unimpaired' },
    { 'tpope/vim-repeat' },
    { 'tpope/vim-surround' },
    { 'tpope/vim-dispatch' },
    -- { 'tpope/vim-eunuch' },
    { 'tpope/vim-vinegar' },
    { 'tpope/vim-speeddating' },

    -- NAVIGATION
    { 'easymotion/vim-easymotion' },

    -- AI
    {
      "echasnovski/mini.diff",
      config = function()
        local diff = require("mini.diff")
        diff.setup({
          -- Disabled by default
          source = diff.gen_source.none(),
        })
      end,
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown", "codecompanion" },
        dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
        opts = {
            file_types = { "markdown", "codecompanion" },
            render_modes = { "n", "i" }, -- render in Normal and Insert only
            -- optional: if the marks disappear on the cursor line while typing, disable anti‑conceal
                -- anti_conceal = { enabled = false },
            },
            config = function(_, opts)
                require("render-markdown").setup(opts)
                -- make TS treat CodeCompanion buffers as markdown
                pcall(vim.treesitter.language.register, "markdown", "codecompanion")
            end,
        },
    {
        "olimorris/codecompanion.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        config = function()
            require("codecompanion").setup({
                        adapters = {
                            http = {
                                ollama_remote = function()
                                    return require("codecompanion.adapters").extend("ollama", {
                                            env = {
                                                url = "http://dictapp2.jplsystemes.com:11434",
                                                api_key = "OK",
                                            },
                                            headers = {
                                                ["Content-Type"] = "application/json",
                                                ["Authorization"] = "Bearer ${api_key}",
                                            },
                                            parameters = {
                                                sync = true,
                                                think = false
                                            },
                                            schema = {
                                                model = {
                                                    default = "Qwen3:8b",
                                                },
                                                num_ctx = {
                                                    default = 32768,
                                                },
                                                think = {
                                                    default = false,
                                                },
                                            },
                                        })
                                end,
                                mammouth = function()
                                    return require("codecompanion.adapters").extend("openai_compatible", {
                                            name = "mammouth",
                                            env = {
                                                -- Replace with Mammouth’s endpoint
                                                -- common patterns: "https://api.mammouth.ai/v1" or "https://api.mammouth.ai"
                                                url = "https://api.mammouth.ai/",
                                                api_key = "sk-OxRcVBot8J4Du93T0BuUMw"
                                            },
                                            -- If Mammouth requires a nonstandard header, uncomment and adjust:
                                            -- headers = function(env)
                                                --   return { ["Authorization"] = "Bearer " .. env.api_key }
                                                --   -- or: return { ["X-API-Key"] = env.api_key }
                                            -- end,
                                            -- If their chat endpoint isn’t /v1/chat/completions, map it here:
                                            -- endpoints = { chat_completions = "/v1/chat/completions" },
                                        })
                                end,
                            },
                        },
                        strategies = {
                            chat = {
                                adapter = "ollama_remote",
                                -- model = "claude-4-sonnet-20250522"
                            },
                            inline = {
                                adapter = "ollama_remote",
                            },
                            agent = {
                                adapter = "ollama_remote",
                                -- model = "claude-4-sonnet-20250522"
                            },
                        },
                    })
        end
    },


    -- AUTOCOMPLETE
    {
        "neovim/nvim-lspconfig",
        lazy = false,
        dependencies = { 'saghen/blink.cmp' },
        opts = {
            servers = {
                lua_ls = {}
            },
        },
        config = function(_, opts)
            local lspconfig = require('lspconfig')
            for server, config in pairs(opts.servers) do
                config.capabilities = require('blink.cmp').get_lsp_capabilities(config.capabilities)
                lspconfig[server].setup(config)
            end
        end
    },
    {
        'saghen/blink.cmp',
        -- optional: provides snippets for the snippet source
        dependencies = { 'L3MON4D3/LuaSnip', version = 'v2.*', build = "make install_jsregexp" },

        -- use a release tag to download pre-built binaries
        version = '1.*',
        opts = {
            snippets = { preset = 'luasnip' },

            keymap = {
                preset = 'enter',
                ['<TAB>'] = { 'accept', 'fallback' },
            },

            appearance = {
                -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
                -- Adjusts spacing to ensure icons are aligned
                nerd_font_variant = 'mono'
            },

            -- (Default) Only show the documentation popup when manually triggered
            completion = { documentation = { auto_show = true }, accept = { auto_brackets = { enabled = true } }, },

            -- Default list of enabled providers defined so that you can extend it
            -- elsewhere in your config, without redefining it, due to `opts_extend`
            sources = {
                default = { 'lsp', 'path', 'snippets'},
                providers = {
                    buffer = {
                        opts = {
                            -- function returns all listed buffers for completion
                                get_bufnrs = vim.api.nvim_list_bufs
                                -- or if you want only normal buffers:
                                    -- get_bufnrs = function()
                                        --     return vim.tbl_filter(function(bufnr)
                                                --         return vim.bo[bufnr].buftype == ''
                                            --     end, vim.api.nvim_list_bufs())
                                    -- end
                                }
                            }
                        }
            },

            -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
            -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
            -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
            --
            -- See the fuzzy documentation for more information
            fuzzy = { implementation = "prefer_rust_with_warning" },
        },
        opts_extend = { "sources.default" }
    },
    { 'codota/tabnine-nvim', build = "./dl_binaries.sh" },
    {
        'rafamadriz/friendly-snippets',
    },
    {
        "L3MON4D3/LuaSnip",
        -- follow latest release.
        version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
        -- install jsregexp (optional!).
        build = "make install_jsregexp"
    },

    -- LSP
    {
        "mason-org/mason-lspconfig.nvim",
        opts = {},
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
        },
    },
    { 'onsails/lspkind.nvim' },
    {
        "ray-x/lsp_signature.nvim",
        event = "VeryLazy",
        opts = {},
        config = function(_, opts) require'lsp_signature'.setup(opts) end
    },


    -- FILES
    { 'nvim-treesitter/nvim-treesitter' },
    { "junegunn/fzf", build = "./install --bin" },
    {
        "ibhagwan/fzf-lua",
        -- optional for icon support
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            -- calling `setup` is optional for customization
            require("fzf-lua").setup({})
        end
    },

    -- GIT
    {
        'tpope/vim-fugitive',
        config = function()
        end
    },
    { 'tommcdo/vim-fugitive-blame-ext' },
    { 'whiteinge/diffconflicts' },

    -- LINT
    {
        'w0rp/ale',
        config = function()
            -- ALE
            -- vim.g.ale_php_phpstan_executable = "./vendor/bin/phpstan"
            -- vim.g.ale_php_phpstan_options = "--level max"
            vim.g.ale_php_cs_fixer_executable = "./vendor/friendsofphp/php-cs-fixer/php-cs-fixer"
            vim.g.ale_php_cs_fixer_options = "--rules='{\"braces\": {\"position_after_control_structures\": \"next\", \"position_after_functions_and_oop_constructs\": \"next\", \"position_after_anonymous_constructs\": \"next\"}, \"control_structure_continuation_position\": {\"position\": \"next_line\"}, \"no_spaces_after_function_name\": true}'"
            vim.g.ale_virtualtext_cursor = 0
            vim.g.ale_fixers = {
                md = {"trim_whitespace"},
                php = {"php_cs_fixer", "trim_whitespace"},
                javascript = {"eslint", "trim_whitespace"},
                ruby = {"trim_whitespace"},
                vue = {"eslint", "trim_whitespace"},
                yaml = {"trim_whitespace"},
                twig = {"trim_whitespace"},
                dart = {"trim_whitespace"},
                lua = {"trim_whitespace"},
            }
            vim.g.ale_fix_on_save = 1
            vim.g.ale_disable_lsp = 1
            vim.g.ale_linters_ignore = {
                php = {"phpcs"},
                ruby = {"rubocop", "solargraph"}
            }
        end
    },


    -- FORMAT
    { 'junegunn/vim-easy-align' },
    { 'ntpeters/vim-better-whitespace' },
    { 'Yggdroot/indentLine' },
    { 'sheerun/vim-polyglot' },

    -- MOTIONS
    { 'michaeljsmith/vim-indent-object' },
    { 'wellle/targets.vim' },
    { 'machakann/vim-sandwich' },
    { 'kana/vim-operator-user' },

    -- SEARCH
    { 'henrik/vim-indexed-search' },
    { 'mhinz/vim-grepper' },
    { 'dkprice/vim-easygrep' },

    -- MISC
    { 'romainl/vim-qf' },
    { 'simeji/winresizer' },
    { 'sjl/gundo.vim' },
    { 'mhinz/vim-startify' },
    { 'benmills/vimux' },
    { '907th/vim-auto-save' },
    { 'terryma/vim-multiple-cursors' },
    { 'svermeulen/vim-yoink' },
    -- { 'jiangmiao/auto-pairs' },
    {
        'windwp/nvim-autopairs',
        event = "InsertEnter",
        config = true
        -- use opts = {} for passing setup options
        -- this is equivalent to setup({}) function
        },
    { 'AndrewRadev/linediff.vim' },
    { 'mbbill/undotree' },
    { 'norcalli/nvim-colorizer.lua' },
    { 'numToStr/Comment.nvim' },

    -- PHP
    -- { 'tobyS/php-accessors.vim' },
    { 'adoy/vim-php-refactoring-toolbox' },
    { 'mfussenegger/nvim-dap' },
    { 'rcarriga/nvim-dap-ui' },
    { 'theHamsta/nvim-dap-virtual-text' },

    -- HTML
    { 'mattn/emmet-vim' },

    -- RUBY
    { 'vim-utils/vim-ruby-fold' },
    { 'vim-ruby/vim-ruby' },

    -- DART
    { 'dart-lang/dart-vim-plugin' },
    { 'tiagofumo/dart-vim-flutter-layout' },
    { 'nvim-lua/plenary.nvim' },
    { 'stevearc/dressing.nvim' }, -- optional for vim.ui.select
    { 'akinsho/flutter-tools.nvim' },

    -- UI
    { 'nvim-treesitter/nvim-treesitter-context' },
    { 'nvim-lualine/lualine.nvim',
        dependencies = {
            'nvim-tree/nvim-web-devicons',
            "SmiteshP/nvim-navic",
            "arkav/lualine-lsp-progress"
        }
    },
    { 'rcarriga/nvim-notify' },

}


-- LAZY.NVIM
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup(plugins, opts)

-- Plugin options + Mappings
vim.g.mapleader = " "

-- Mappings
vim.api.nvim_set_keymap('i', 'jk', '<Esc>', { noremap = true })
vim.api.nvim_set_keymap('i', 'kj', '<Esc>', { noremap = true })
vim.api.nvim_set_keymap('n', '<C-j>', '<C-W>j', { noremap = true })
vim.api.nvim_set_keymap('n', '<C-k>', '<C-W>k', { noremap = true })
vim.api.nvim_set_keymap('n', '<C-h>', '<C-W>h', { noremap = true })
vim.api.nvim_set_keymap('n', '<C-l>', '<C-W>l', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>w', ':w!<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>ve', ':e ~/.config/nvim/init.lua<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>pe', ':e app/config/params.dev.yml<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>vr', ':so ~/.vimrc<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>p', '"0p', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>P', '"0P', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>j', ':cn<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>k', ':cp<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>e', ':Explore<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', 'K', ':lua vim.lsp.buf.hover()<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<leader>db', ':DBUI<CR>', { noremap = true })

vim.api.nvim_set_keymap("n", "<leader>ac", "<cmd>CodeCompanionChat<cr>", { desc = "AI Chat" })
vim.api.nvim_set_keymap("n", "<leader>ae", "<cmd>CodeCompanionActions<cr>", { desc = "AI Actions on selection" })
vim.api.nvim_set_keymap("v", "<leader>ae", "<cmd>CodeCompanionActions<cr>", { desc = "AI Actions on selection" })


-- Search and Replace
vim.api.nvim_set_keymap('n', '<leader>s', ':%s//g<Left><Left>', { noremap = true })
vim.api.nvim_create_user_command('W', 'w !sudo tee % > /dev/null', {})

-- Plugin specific configurations (examples)
vim.g.EasyGrepCommand = 1
vim.g.EasyGrepRecursive = 1


-- Grepper
vim.g.grepper = {
    tools = {'rg', 'ag', 'ack-grep', 'grep', 'findstr', 'ack', 'pt', 'sift', 'git'}
}

-- now configure the 'rg' entry specifically:
vim.g.grepper.rg = {
  -- (A) if you want to _limit results_ and _skip huge files_:
  prg = 'rg',
  args = {
    '--vimgrep',
    '--smart-case',
    '--hidden',
    '--glob', '!.git/*',
    '--max-count', '5000',     -- stop after 5k matches
    '--max-filesize', '5MB',   -- skip files > 5MB
  },

  -- (B) if you want to _timeout_ the whole search after e.g. 5s:
  --    on macOS install GNU coreutils:  `brew install coreutils`
  --    it gives you `gtimeout` (on Linux you can just use `timeout`)
  -- prg  = 'gtimeout',
  -- args = {
  --   '5s',                      -- kill the child process after 5 seconds
  --   'rg',                      -- the real program
  --   '--vimgrep',
  --   '--smart-case',
  --   '--hidden',
  --   '--glob', '!.git/*',
  --   -- you can still add --max-count, --max-filesize here if you like
  -- },
}

-- FUGITIVE
vim.api.nvim_set_keymap('n', '<leader>gs', ':Git<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>gd', ':Gdiff<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>gb', ':Git blame<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<leader>gw', ':Gwrite<CR>', { noremap = true, silent = true })

-- GREPPER
vim.api.nvim_set_keymap('n', '<leader>g', ':Grepper<cr>', { noremap = true, silent = true })

-- For <Plug> mappings, check if the plugin supports Lua or how it handles <Plug> in Lua.
-- Example (this may not work depending on the plugin's Lua support):
vim.cmd('nnoremap <leader>g :Grepper<cr>')
vim.cmd('nmap gf <plug>(GrepperOperator)')
vim.cmd('xmap gf <plug>(GrepperOperator)')

-- Enable persistent undo
vim.opt.undofile = true
-- Set the directory where undo files will be stored
vim.opt.undodir = vim.fn.expand('~/.config/nvim/undo')

-- FZF-Lua
vim.keymap.set("n", "<leader>f", "<cmd>lua require('fzf-lua').files()<CR>", { silent = true })
vim.keymap.set("n", "<leader>b", "<cmd>lua require('fzf-lua').buffers()<CR>", { silent = true })

-- STARTIFY
vim.g.startify_change_to_dir = 0


-- YAML specific settings
vim.api.nvim_create_autocmd("FileType", {
    pattern = "yaml",
    callback = function()
        vim.bo.expandtab = true
        vim.bo.shiftwidth = 4
        vim.bo.tabstop = 4
    end,
})

-- DBOUT specific settings
vim.api.nvim_create_autocmd("FileType", {
    pattern = "dbout",
    callback = function()
        vim.opt_local.foldenable = false
    end,
})

-- COMMENTARY
require('Comment').setup()




local lspconfig = require("lspconfig")
local util = require("lspconfig.util")
local navic = require("nvim-navic")
local on_attach = function(client, bufnr)
    if client.server_capabilities.documentSymbolProvider then
        navic.attach(client, bufnr)
    end
end

-- MASON LSP
require("mason-lspconfig").setup({
  ensure_installed = {
    "lua_ls", "intelephense", "cssls",
    "vuels",        -- replace "vuels"
    "denols", "jsonls",
    -- verify the exact twig server id you use:
    -- "twiggy_language_server" (or the correct one from :Mason)
  },
  handlers = {
    -- default for most servers
    function(server)
      lspconfig[server].setup({})
    end,

    -- Intelephense
    ['intelephense'] = function()
      local caps = (pcall(require, "blink.cmp") and require("blink.cmp").get_lsp_capabilities())
                   or (pcall(require, "cmp_nvim_lsp") and require("cmp_nvim_lsp").default_capabilities())
                   or nil
      lspconfig.intelephense.setup({
        capabilities = caps,
        settings = {
          intelephense = {
            files = {
              maxSize = 5000000,
              exclude = {
                "**/node_modules/**", "**/.git/**",
                "**/var/cache/**", "**/storage/**",
              },
            },
            completion = {
              insertUseDeclaration = true,
              fullyQualifyGlobalConstantsAndFunctions = false,
              maxItems = 25,
            },
            environment = { includePaths = { "vendor" } },
            diagnostics = { enable = true },
          },
        },
        on_attach = on_attach
      })
    end,

    -- Deno: only in deno projects
    ['denols'] = function()
      local util = require("lspconfig.util")
      lspconfig.denols.setup({
        root_dir = util.root_pattern("deno.json", "deno.jsonc"),
        on_attach = on_attach
      })
    end,

    ['vuels'] = function()
      lspconfig.vuels.setup({
        -- enable takeOverMode if you want it to handle TS/JS in Vue projects:
        -- filetypes = { "vue", "typescript", "javascript", "javascriptreact", "typescriptreact" },
        on_attach = on_attach
      })
    end,

    ['twiggy_language_server'] = function()
        lspconfig.twiggy_language_server.setup({
                filetypes = {"twig", "html.twig"},
                settings = {
                    twiggy = {
                        diagnostics = {
                            twigCsFixer = false,   -- or false, but it must be set!
                        },
                        framework = 'symfony',
                        phpExecutable = 'php',
                        symfonyConsolePath = 'bin/console',
                    },
                },
                on_attach = on_attach
            })
    end
  },
})

local function navic_location()
  if not navic.is_available() then return "" end
  return navic.get_location()
end


-- DISABLE SWAP FOR LARGE FILES
vim.api.nvim_create_autocmd("BufReadPre", {
  group = vim.api.nvim_create_augroup("DisableSwapForLargeFiles", { clear = true }),
  callback = function(args)
    local file_size = vim.fn.getfsize(vim.fn.expand(args.file))
    if file_size > 50 * 1024 * 1024 then
      vim.opt_local.swapfile = false
    end
  end,
})

-- LUALINE
require'treesitter-context'.setup{
  enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
  multiwindow = false, -- Enable multiwindow support.
  max_lines = 0, -- How many lines the window should span. Values <= 0 mean no limit.
  min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
  line_numbers = true,
  multiline_threshold = 20, -- Maximum number of lines to show for a single context
  trim_scope = 'outer', -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
  mode = 'cursor',  -- Line used to calculate context. Choices: 'cursor', 'topline'
  -- Separator between context and content. Should be a single character string, like '-'.
  -- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
  separator = nil,
  zindex = 20, -- The Z-index of the context window
  on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
}
require('lualine').setup {
  options = {
    icons_enabled = true,
    theme = 'material',
    component_separators = { left = '', right = ''},
    section_separators = { left = '', right = ''},
    disabled_filetypes = {
      statusline = {},
      winbar = {},
    },
    ignore_focus = {},
    always_divide_middle = false,
    always_show_tabline = true,
    globalstatus = false,
    refresh = {
      statusline = 1000,
      tabline = 1000,
      winbar = 1000,
      refresh_time = 16,
      events = {
        'WinEnter',
        'BufEnter',
        'BufWritePost',
        'SessionLoadPost',
        'FileChangedShellPost',
        'VimResized',
        'Filetype',
        'CursorMoved',
        'CursorMovedI',
        'ModeChanged',
        'LspProgress', -- Add LSP progress events
        'LspAttach',
        'LspDetach',
      },
    }
  },
  sections = {
      lualine_a = { 'mode' },
      lualine_b = { 'branch' },
      lualine_c = {
          { 'filename' },
          -- { 'filetype' },
          { navic_location },
      },
      lualine_x = {
          'diagnostics',
          'lsp_status',
      },
      lualine_y = {
          'encoding',
          'fileformat',
      },
      lualine_z = { 'location', 'progress' },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {'filename'},
    lualine_x = {'location', 'filetype'},
    lualine_y = {},
    lualine_z = {}
  },
  tabline = {},
  winbar = {},
  inactive_winbar = {},
  extensions = {}
}


-- VIM-NOTIFY
vim.notify = require("notify")


-- LUASNIP
require('luasnip.loaders.from_vscode').lazy_load()

-- TABNINE
require('tabnine').setup({
  disable_auto_comment=true,
  accept_keymap="<Tab>",
  dismiss_keymap = "<C-]>",
  debounce_ms = 800,
  suggestion_color = {gui = "#808080", cterm = 244},
  exclude_filetypes = {"TelescopePrompt", "NvimTree"},
  log_file_path = nil, -- absolute path to Tabnine log file
  ignore_certificate_errors = false,
  -- workspace_folders = {
  --   paths = { "/your/project" },
  --   get_paths = function()
  --       return { "/your/project" }
  --   end,
  -- },
})

-- vim.lsp.set_log_level("trace")
-- vim.lsp.set_log_level("debug")
-- MARKDOWN
-- Make Treesitter use the markdown parser for CodeCompanion buffers
-- pcall(vim.treesitter.language.register, "markdown", "codecompanion")

-- Force-enable TS highlighting for both markdown and codecompanion buffers
-- local aug = vim.api.nvim_create_augroup("MarkdownTSForce", { clear = true })
-- vim.api.nvim_create_autocmd("FileType", {
--   group = aug,
--   pattern = { "markdown", "codecompanion" }, -- adjust if your ft differs; check with :echo &filetype
--   callback = function(ev)
--     -- Neovim ≥ 0.10: idempotent, safe to call repeatedly
--     pcall(vim.treesitter.start, ev.buf, "markdown")
--     -- Optional polish
--     vim.opt_local.conceallevel = 2
--   end,
-- })

-- Fallback for Neovim 0.9.x (kept safe even on 0.10)
-- vim.api.nvim_create_autocmd("BufEnter", {
--   group = aug,
--   pattern = "*",
--   callback = function()
--     pcall(vim.cmd, "silent! TSBufEnable highlight")
--   end,
-- })
