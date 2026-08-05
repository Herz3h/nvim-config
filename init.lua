vim.g.python3_host_prog = "/usr/bin/python3"
if vim.fn.has("macunix") == 1 then
	vim.g.python3_host_prog = "/usr/bin/python3"
end

-- General Configuration
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.number = true
vim.o.signcolumn = "yes"
vim.o.guifont = "Monaco:h11"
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
vim.filetype.plugin = "on"
-- vim.opt.iskeyword:append({'$'})
-- vim.lsp.set_log_level("off")

-- Theme
vim.cmd("syntax enable")
vim.o.termguicolors = true

-- Timeout
vim.o.timeout = true
vim.o.ttimeout = true
vim.o.timeoutlen = 500

-- Virtual text
vim.diagnostic.config({
	virtual_text = false,
	virtual_lines = {
		current_line = true,
	},
})

local plugins = {
	-- THEMES
	{
		"scottmckendry/cyberdream.nvim",
		lazy = false,
		priority = 1000,
		config = function()
		end,
	},
	{
		'patstockwell/vim-monokai-tasty',
	},
	{ 'kartikp10/noctis.nvim', dependencies = { 'rktjmp/lush.nvim' }},
	{ 'rileytwo/kiss' },
	{ 'Abstract-IDE/Abstract-cs' },

	-- TPOPE
	{ "tpope/vim-abolish" },
	{ "tpope/vim-unimpaired" },
	{ "tpope/vim-repeat" },
	{ "tpope/vim-surround" },
	{ "tpope/vim-dispatch" },
	-- { 'tpope/vim-eunuch' },
	{ "tpope/vim-vinegar" },
	{ "tpope/vim-speeddating" },

	-- NAVIGATION
	{ "easymotion/vim-easymotion" },

	-- AI
	{
		"nickjvandyke/opencode.nvim",
		version = "*", -- Dernier tag stable
		config = function()
			---@type opencode.Opts
			vim.g.opencode_opts = {
				-- Optionnel : si ton serveur OpenCode tourne sur un port spécifique
				-- server = { url = "http://127.0.0.1:8080" }
			}

			vim.o.autoread = true -- Requis pour recharger automatiquement les fichiers modifiés par l'IA

			-- REMPLACÉ <C-a> par <leader>a pour éviter le conflit avec le préfixe Tmux
			vim.keymap.set({ "n", "x" }, "<leader>a", function() require("opencode").ask("@this: ") end,                    { desc = "Demander à OpenCode…" })
			vim.keymap.set({ "n", "x" }, "<C-x>",      function() require("opencode").select() end,                          { desc = "Sélectionner OpenCode…" })
			vim.keymap.set({ "n", "x" }, "go",         function() return require("opencode").operator("@this ") end,         { desc = "Ajouter la sélection à OpenCode", expr = true })
			vim.keymap.set({ "n" },      "goo",        function() return require("opencode").operator("@this ") .. "_" end,  { desc = "Ajouter la ligne à OpenCode", expr = true })
			vim.keymap.set({ "n" },      "<S-C-u>",    function() require("opencode").command("session.half.page.up") end,   { desc = "Défiler OpenCode vers le haut" })
			vim.keymap.set({ "n" },      "<S-C-d>",    function() require("opencode").command("session.half.page.down") end, { desc = "Défiler OpenCode vers le bas" })
		end,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown", "codecompanion" },
		dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
		opts = {
			file_types = { "markdown", "codecompanion" },
			render_modes = { "n", "i" }, -- render in Normal and Insert only
		},
		config = function(_, opts)
			require("render-markdown").setup(opts)
			-- make TS treat CodeCompanion buffers as markdown
			pcall(vim.treesitter.language.register, "markdown", "codecompanion")
		end,
	},
	{
		"olimorris/codecompanion.nvim",
		dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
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
									think = false,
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
									api_key = "sk-OxRcVBot8J4Du93T0BuUMw",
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
		end,
	},

	-- AUTOCOMPLETE
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		dependencies = { "saghen/blink.cmp" },
	},
	{
		"saghen/blink.cmp",
		-- optional: provides snippets for the snippet source
		dependencies = {
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			build = "make install_jsregexp",
		},

		-- use a release tag to download pre-built binaries
		version = "1.*",
		opts = {
			snippets = {
				preset = "luasnip",
			},

			keymap = {
				preset = "enter",
				["<TAB>"] = { "accept", "fallback" },
				["<C-l>"] = { "show", "fallback" },
			},

			appearance = {
				-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
				-- Adjusts spacing to ensure icons are aligned
				nerd_font_variant = "mono",
			},

			-- (Default) Only show the documentation popup when manually triggered
			completion = {
				documentation = {
					auto_show = true,
				},
				accept = {
					auto_brackets = {
						enabled = true,
					},
				},
			},

			-- Default list of enabled providers defined so that you can extend it
			-- elsewhere in your config, without redefining it, due to `opts_extend`
			            sources = {
                default = { "lsp", "buffer", "path", "snippets", "dadbod" },
                providers = {
                    dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
                    lsp = {
                        transform_items = function(_, items)
                            if vim.bo.filetype == "php" then
                                return vim.tbl_filter(function(item)
                                    if item.label:find("-") then
                                        return false
                                    end
                                    return true
                                end, items)
                            end
                            return items
                        end,
                    },
                    buffer = {
                        opts = {
                            get_bufnrs = function()
                                local ft = vim.bo.filetype
                                return vim.tbl_filter(function(bufnr)
                                    return vim.bo[bufnr].buftype == ''
                                        and vim.bo[bufnr].filetype == ft
                                end, vim.api.nvim_list_bufs())
                            end,
                        },
                    },
                },
            },

			-- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
			-- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
			-- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
			--
			-- See the fuzzy documentation for more information
			fuzzy = {
				implementation = "prefer_rust_with_warning",
			},
		},
		opts_extend = { "sources.default" },
	},
	{
		"codota/tabnine-nvim",
		build = "./dl_binaries.sh",
		commit = "6d209e52239e09e19c4913595cb253d2c364afa8",
		config = function()
			require("tabnine").setup({
				disable_auto_comment = true,
				accept_keymap = "<Tab>",
				dismiss_keymap = "<C-]>",
				debounce_ms = 800,
				suggestion_color = {
					gui = "#808080",
					cterm = 244,
				},
				exclude_filetypes = { "TelescopePrompt", "NvimTree", "php" },
				ignore_certificate_errors = false,
				node_path = "/Users/jpldev/.nvm/versions/node/v18.20.4/bin/node",
			})
		end,
	},
	{ "rafamadriz/friendly-snippets" },
	{
		"L3MON4D3/LuaSnip",
		-- follow latest release.
		version = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
		-- install jsregexp (optional!).
		build = "make install_jsregexp",
	}, -- LSP
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {},
		dependencies = { {
			"mason-org/mason.nvim",
			opts = {},
		}, "neovim/nvim-lspconfig" },
	},
	{ "onsails/lspkind.nvim" },
	{
		"ray-x/lsp_signature.nvim",
		event = "VeryLazy",
		opts = {},
		config = function(_, opts)
			require("lsp_signature").setup(opts)
		end,
	}, -- FILES
{ "nvim-treesitter/nvim-treesitter", lazy = false, },
	-- {
	-- 	"junegunn/fzf",
	-- 	build = "./install --bin",
	-- },
	-- {
	-- 	"ibhagwan/fzf-lua",
	-- 	-- optional for icon support
	-- 	dependencies = { "nvim-tree/nvim-web-devicons" },
	-- 	config = function()
	-- 		-- calling `setup` is optional for customization
	-- 		require("fzf-lua").setup({})
	-- 	end,
	-- }, -- GIT
	{
		"tpope/vim-fugitive",
		config = function() end,
	},
	{
		'shumphrey/fugitive-gitlab.vim'
	},
	{ 'lewis6991/gitsigns.nvim' },
	{
		"esmuellert/codediff.nvim",
		cmd = "CodeDiff",
		opts = {},
	},
	{ "tommcdo/vim-fugitive-blame-ext" },

	-- LINT
	{
		"stevearc/conform.nvim",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = function()
			local conform = require("conform")
			local util = require("conform.util")

			-- Detect php-cs-fixer: prefer project vendor, then mason, then global
			local function find_php_cs_fixer()
				local cwd = vim.loop.cwd()
				local vendor = cwd .. "/vendor/bin/php-cs-fixer"
				if util.find_executable({ vendor }) then
					return vendor
				end

				local mason_path = vim.fn.stdpath("data") .. "/mason/bin/php-cs-fixer"
				if util.find_executable({ mason_path }) then
					return mason_path
				end

				-- fall back to system PATH lookup
				return util.find_executable({ "php-cs-fixer", "/usr/local/bin/php-cs-fixer" })
			end

			-- Compact JSON rules string (replace with your rules or remove and use .php-cs-fixer.php)
			local php_cs_rules = table.concat({
				'{"braces": {"position_after_control_structures": "next",',
				'"position_after_functions_and_oop_constructs": "next",',
				'"position_after_anonymous_constructs": "next"},',
				'"control_structure_continuation_position": {"position": "next_line"},',
				'"no_spaces_after_function_name": true}',
			})

			conform.formatters.php_cs_fixer = {
				append_args = { "--rules=" .. php_cs_rules },
				-- append_args may also be a function(self, ctx) return { ... } end
			}
			return {
				-- enable format on save globally (tweak per-filetype with autocmds if desired)
				format_on_save = {
					timeout_ms = 1200,
					lsp_format = "never", -- use LSP if no external formatter available
				},
				formatters_by_ft = {
					php = { "php_cs_fixer", "trim_whitespace" },
					sql = { "sleek", "trim_whitespace" },
					javascript = { "eslint_d", "trim_whitespace" },
					["_"] = { "trim_whitespace" },
				},

				-- extra options
				notify_on_error = true,
				log_level = vim.log.levels.WARN,
			}
		end,
	},

	-- FORMAT
	{ "junegunn/vim-easy-align" },
	-- { "ntpeters/vim-better-whitespace" },
	{ "sheerun/vim-polyglot" },
	-- MOTIONS
	{ "michaeljsmith/vim-indent-object" },
	{ "wellle/targets.vim" },
	{ "machakann/vim-sandwich" },
	{ "kana/vim-operator-user" },

	-- SEARCH
	{ "henrik/vim-indexed-search" },
	{ "dkprice/vim-easygrep" },

	-- MISC
	{
		"okuuva/auto-save.nvim",
		version = '^1.0.0', -- see https://devhints.io/semver, alternatively use '*' to use the latest tagged release
		cmd = "ASToggle", -- optional for lazy loading on command
		event = { "InsertLeave", "TextChanged" }, -- optional for lazy loading on trigger events
	},
	{ "romainl/vim-qf" },
	{ "simeji/winresizer" },
	{ "benmills/vimux" },
	{ "terryma/vim-multiple-cursors" },
	{ "svermeulen/vim-yoink" }, -- { 'jiangmiao/auto-pairs' },
	{ "tpope/vim-dadbod" },
	{ "kristijanhusak/vim-dadbod-completion" },
	{
		"nvim-mini/mini.pairs",
		event = "VeryLazy",
		opts = {
			modes = { insert = true, command = false, terminal = false },
			-- skip autopair when next character is one of these
			skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
			-- skip autopair when the cursor is inside these treesitter nodes
			skip_ts = { "string" },
			-- skip autopair when next character is closing pair
			-- and there are more closing pairs than opening pairs
			skip_unbalanced = true,
			-- better deal with markdown code blocks
			markdown = true,
		},
	},
	{ "AndrewRadev/linediff.vim" },
	{ "mbbill/undotree" },
	{ "norcalli/nvim-colorizer.lua" },

	-- PHP
	-- { 'tobyS/php-accessors.vim' },
	{ "mfussenegger/nvim-dap" },
	{ "rcarriga/nvim-dap-ui" },
	{ "theHamsta/nvim-dap-virtual-text" }, -- HTML
	{ "mattn/emmet-vim" },       -- RUBY
	{ "vim-utils/vim-ruby-fold" },
	{ "vim-ruby/vim-ruby" },       -- DART
	{ "nvim-lua/plenary.nvim" },

	-- FLUTTER & DART SETUP
	{
		"mfussenegger/nvim-dap",
		dependencies = { "rcarriga/nvim-dap-ui", "nvim-neotest/nvim-nio" },
		config = function()
			local dap, dapui = require("dap"), require("dapui")
			dapui.setup()

			-- Auto open/close DAP UI
			dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
			-- dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
			-- dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
		end
	},
	{
		"akinsho/flutter-tools.nvim",
		lazy = false, -- Important: don't lazy load this for best results
		dependencies = { "nvim-lua/plenary.nvim", "mfussenegger/nvim-dap" },
		config = function()
			require("flutter-tools").setup({
					debugger = {
						enabled = true,
						run_via_dap = true,
						register_configurations = function(paths)
							require("dap").adapters.dart = {
								type = "executable",
								command = paths.flutter_bin, -- Automatically finds your flutter path
								args = { "debug-adapter" },
							}
						end,
					},
					dev_log = { enabled = false }, -- Set to true if you want a separate log buffer
						lsp = {
							color_utils = { enabled = true },
							settings = {
								showTodos = true,
								completeFunctionCalls = true,
							}
						}
					})
			end,
		},



	{ "nvim-treesitter/nvim-treesitter-context" },
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons", "SmiteshP/nvim-navic", 		"arkav/lualine-lsp-progress" },
	},
	{
		"folke/trouble.nvim",
		opts = {}, -- for default options, refer to the configuration section for custom setup.
		cmd = "Trouble",
		keys = {
			{
				"<leader>xx",
				"<cmd>Trouble diagnostics toggle<cr>",
				desc = "Diagnostics (Trouble)",
			},
			{
				"<leader>xX",
				"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
				desc = "Buffer Diagnostics (Trouble)",
			},
			{
				"<leader>cs",
				"<cmd>Trouble symbols toggle focus=false<cr>",
				desc = "Symbols (Trouble)",
			},
			{
				"<leader>cl",
				"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
				desc = "LSP Definitions / references / ... (Trouble)",
			},
			{
				"<leader>xL",
				"<cmd>Trouble loclist toggle<cr>",
				desc = "Location List (Trouble)",
			},
			{
				"<leader>xQ",
				"<cmd>Trouble qflist toggle<cr>",
				desc = "Quickfix List (Trouble)",
			},
		},
	},

	-- SNACKS
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		---@type snacks.Config
		opts = {
			bigfile = { enabled = true },
			dashboard = {
				enabled = true,
				preset = {
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{ icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
						{ icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
						{ icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
						{ icon = " ", key = "s", desc = "Restore Session", section = "session" },
						{ icon = "󰒲 ", key = "L", desc = "Lazy", action = ":Lazy", enabled = package.loaded.lazy ~= nil },
						{ icon = " ", key = "q", desc = "Quit", action = ":bd" },
					},
				},
			},
			indent = { enabled = true },
			input = { enabled = true },
			notifier = { enabled = true, timeout = 3000 },
			picker = { enabled = true },
			quickfile = { enabled = true },
			scope = { enabled = true },
			scroll = { enabled = true },
			scratch = { enabled = true },
			statuscolumn = { enabled = true },
			terminal = { enabled = true },
			words = { enabled = true },
			zen = { enabled = true },
			styles = {
				notification = {
					-- wo = { wrap = true }
				},
			},
		},
		keys = {
			{ "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
			{ "<leader>/",      function() Snacks.picker.grep() end, desc = "Grep" },
			{ "<leader>sw",     function() Snacks.picker.grep_word() end, desc = "Visual selection or word", mode = { "n", "x" } },
			{ "<leader>sd",     function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
			{ "<leader>sh",     function() Snacks.picker.help() end, desc = "Help Pages" },
			{ "<leader>sk",     function() Snacks.picker.keymaps() end, desc = "Keymaps" },
			{ "<leader>su",     function() Snacks.picker.undo() end, desc = "Undo History" },
			{ "<leader>ss",     function() Snacks.picker.lsp_symbols() end, desc = "LSP Symbols" },
			-- { "<leader>bd",     function() Snacks.bufdelete() end, desc = "Delete Buffer" },
			{ "<leader>cR",     function() Snacks.rename.rename_file() end, desc = "Rename File" },
			{ "<leader>gB",     function() Snacks.gitbrowse() end, desc = "Git Browse", mode = { "n", "v" } },
			{ "<leader>n",      function() Snacks.picker.notifications() end, desc = "Notification History" },
			{ "<leader>un",     function() Snacks.notifier.hide() end, desc = "Dismiss All Notifications" },
			{ "<leader>.",      function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
			{ "<leader>z",      function() Snacks.zen() end, desc = "Toggle Zen Mode" },
			{ "<leader>Z",      function() Snacks.zen.zoom() end, desc = "Toggle Zoom" },
			{ "<c-/>",          function() Snacks.terminal() end, desc = "Toggle Terminal" },
			{ "<c-_>",          function() Snacks.terminal() end, desc = "which_key_ignore" },
			{ "]]",             function() Snacks.words.jump(vim.v.count1) end, desc = "Next Reference", mode = { "n", "t" } },
			{ "[[",             function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = { "n", "t" } },
		},
		init = function()
			vim.api.nvim_create_autocmd("User", {
				pattern = "VeryLazy",
				callback = function()
					_G.dd = function(...)
						Snacks.debug.inspect(...)
					end
					_G.bt = function()
						Snacks.debug.backtrace()
					end
					if vim.fn.has("nvim-0.11") == 1 then
						vim._print = function(_, ...)
							dd(...)
						end
					else
						vim.print = _G.dd
					end
				end,
			})
		end,
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {},
	},
	{
		"MagicDuck/grug-far.nvim",
		keys = {
			{
				"<leader>g",
				function()
					local grug = require("grug-far")
					grug.open({})
				end,
				desc = "Search & Replace (Grug Far)",
			},
		},
	},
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

vim.g.mapleader = " "
vim.g.maplocalleader = ","

require("lazy").setup({
	spec = plugins,
})

-- Plugin options + Mappings

-- Mappings
vim.api.nvim_set_keymap("i", "jk", "<Esc>", {
	noremap = true,
})
vim.api.nvim_set_keymap("i", "kj", "<Esc>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<C-j>", "<C-W>j", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<C-k>", "<C-W>k", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<C-h>", "<C-W>h", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<C-l>", "<C-W>l", {
	noremap = true,
})
vim.keymap.set('n', '<leader>s', ':w<CR>', { noremap = true, silent = true, desc = 'Save buffer' })

vim.api.nvim_set_keymap("n", "<leader>ve", ":e ~/.config/nvim/init.lua<CR>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<leader>pe", ":e app/config/params.dev.yml<CR>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<leader>p", '"0p', {
	noremap = true,avocat
})
vim.api.nvim_set_keymap("n", "<leader>P", '"0P', {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<leader>j", ":cn<CR>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<leader>k", ":cp<CR>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "<leader>e", ":Explore<CR>", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "K", ":lua vim.lsp.buf.hover()<CR>", {
	noremap = true,
})
vim.keymap.set("n", "<leader>d", "<cmd>CodeDiff<cr>", { desc = "Toggle Diff" })


vim.api.nvim_set_keymap("n", "dI", "d[(", {
	noremap = true,
})
vim.api.nvim_set_keymap("n", "dId", "d])", {
	noremap = true,
})


-- Search and Replace
vim.api.nvim_set_keymap("n", "<leader>s", ":%s//g<Left><Left>", {
	noremap = true,
})
vim.api.nvim_create_user_command("W", "w !sudo tee % > /dev/null", {})

-- Plugin specific configurations (examples)
vim.g.EasyGrepCommand = 1
vim.g.EasyGrepRecursive = 1

-- grep word with motion, grepper style: gfe, gfW, ...
vim.keymap.set("n", "gf", function()
  vim.o.operatorfunc = "v:lua.GrugFarOperator"
  vim.api.nvim_feedkeys("g@", "n", false)
end, { desc = "Grug Far (motion)" })

_G.GrugFarOperator = function()
  local s = vim.fn.getpos("'[") -- [buf, lnum, col, off]
  local e = vim.fn.getpos("']")
  local text
  if s[2] == 0 or s[2] ~= e[2] then
    -- multiline: fallback yank
    local r = vim.fn.getreg('"')
    vim.cmd('silent! normal gv"uy')
    local t = vim.fn.getreg('"')
    vim.fn.setreg('"', r)
    text = vim.trim(t)
  else
    local line = vim.fn.getline(s[2])
    text = vim.trim(string.sub(line, s[3], e[3]))
  end
  if not text or text == "" then
    return
  end
  require("grug-far").open({
    prefills = { search = text },
  })
end

-- gf in visual mode: use selection
vim.keymap.set("x", "gf", function()
  local reg = vim.fn.getreg('"')
  vim.cmd('normal! gv"uy')
  local text = vim.trim(vim.fn.getreg('"'))
  vim.fn.setreg('"', reg)
  if text == "" then
    return
  end
  require("grug-far").open({
    prefills = { search = text },
  })
end, { desc = "Grug Far (selection)" })

-- DADBOD
vim.g.dadbod = {
  -- dev = "mysql://user:password@localhost:3306/dbname",
}
vim.keymap.set("n", "<leader>ds", ":new<CR>:set ft=sql<CR>", { desc = "New SQL buffer" })
vim.keymap.set({ "n", "x" }, "<leader>db", ":DB<CR>", { desc = "Execute SQL query" })
vim.api.nvim_set_keymap("n", "<leader>gs", ":Git<CR>", {
	noremap = true,
	silent = true,
})
vim.api.nvim_set_keymap("n", "<leader>gd", ":Gdiff<CR>", {
	noremap = true,
	silent = true,
})
vim.api.nvim_set_keymap("n", "<leader>gb", ":Git blame<CR>", {
	noremap = true,
	silent = true,
})
vim.api.nvim_set_keymap("n", "<leader>gw", ":Gwrite<CR>", {
	noremap = true,
	silent = true,
})

-- EASYMOTION
vim.cmd("nmap <leader>w <plug>(easymotion-prefix)")

-- CLOSE CURRENT BUFFER
vim.keymap.set('n', 'gq', '<Cmd>bp|bd #<CR>', { silent = true })
vim.keymap.set('n', 'gqq', '<Cmd>confirm qall<CR>',    { silent = true })




-- Enable persistent undo
vim.opt.undofile = true
-- Set the directory where undo files will be stored
vim.opt.undodir = vim.fn.expand("~/.config/nvim/undo")

-- Snacks Picker
vim.keymap.set('n', '<leader>f', function() Snacks.picker.files() end, { desc = 'Find Files' })
vim.keymap.set('n', '<leader>b', function() Snacks.picker.buffers() end, { desc = 'Buffers' })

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


local navic = require("nvim-navic")
local on_attach = function(client, bufnr)
	if client.server_capabilities.documentSymbolProvider then
		navic.attach(client, bufnr)
	end
end

local util = require('lspconfig.util')
local base = vim.lsp.protocol.make_client_capabilities()
local capabilities = require("blink.cmp").get_lsp_capabilities(base)

vim.lsp.config("*", {
	capabilities = capabilities,
	on_attach = on_attach,
})

vim.lsp.config("sqlls", {
	cmd = { 'sql-language-server', 'up', '--method', 'stdio' },
    filetypes = { 'sql', 'mysql' },
	root_dir = '/Users/jpldev/config/sql-language-server/'
})

vim.lsp.config("intelephense", {
	settings = {
		intelephense = {
			files = {
				maxSize = 100 * 1024 * 1024,
				exclude = {
					"**/.git/**",
					"**/.svn/**",
					"**/.hg/**",
					"**/CVS/**",
					"**/.DS_Store/**",
					"**/node_modules/**",
					"**/bower_components/**",
					"**/.history/**",
				},
			},
			environment = {
				phpVersion = "8.3",
			},
			completion = {
				insertUseDeclaration = true,
				fullyQualifyGlobalConstantsAndFunctions = false,
				propertyCase = "camel",
				parameterCase = "camel",

			},
		},
	},
})

local vue_language_server_path = vim.fn.stdpath("data")
	.. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
local tsserver_filetypes = { "typescript", "javascript", "javascriptreact", "typescriptreact", "vue" }
local vue_plugin = {
	name = "@vue/typescript-plugin",
	location = vue_language_server_path,
	languages = { "vue" },
	configNamespace = "typescript",
}

-- vim.lsp.config("ts_ls", {
--         init_options = {
--             plugins = {
--                 vue_plugin,
--             },
--         },
--         filetypes = tsserver_filetypes,
--     })
vim.lsp.config("vtsls", {
	filetypes = { "javascript", "typescript", "javascriptreact", "typescriptreact", "vue" },
	settings = {
		vtsls = {
			tsserver = { globalPlugins = { vue_plugin } },
		},
	},
	on_attach = function(client, bufnr)
		if client.name == "vtsls" and client.server_capabilities.signatureHelpProvider then
			client.server_capabilities.signatureHelpProvider = nil
		end
	end,
})

require("mason").setup()
require("mason-lspconfig").setup({
	ensure_installed = { "sqlls", "lua_ls", "intelephense", "cssls", "vue_ls@3.0.0", "vtsls", "jsonls" },
})

local function navic_location()
	if not navic.is_available() then
		return ""
	end
	return navic.get_location()
end

-- DISABLE SWAP FOR LARGE FILES
vim.api.nvim_create_autocmd("BufReadPre", {
	group = vim.api.nvim_create_augroup("DisableSwapForLargeFiles", {
		clear = true,
	}),
	callback = function(args)
		local file_size = vim.fn.getfsize(vim.fn.expand(args.file))
		if file_size > 50 * 1024 * 1024 then
			vim.opt_local.swapfile = false
		end
	end,
})

-- TREESITTER
require("nvim-treesitter.config").setup({
	ensure_installed = { "vue", "html", "javascript", "typescript", "php", "css", "json" },
	auto_install = true,
	highlight = { enable = true },
})

-- TREESITTEr CONTEXT
require'treesitter-context'.setup{
  enable = true,
  multiwindow = false,
  max_lines = 0,
  min_window_height = 0,
  line_numbers = true,
  multiline_threshold = 20,
  trim_scope = 'outer',
  mode = 'cursor',
  separator = nil,
  zindex = 20,
  on_attach = nil,
}

-- LUALINE
require("lualine").setup({
	options = {
		icons_enabled = true,
		theme = "material",
		component_separators = {
			left = "",
			right = "",
		},
		section_separators = {
			left = "",
			right = "",
		},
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
				"WinEnter",
				"BufEnter",
				"BufWritePost",
				"SessionLoadPost",
				"FileChangedShellPost",
				"VimResized",
				"Filetype",
				"CursorMoved",
				"CursorMovedI",
				"ModeChanged",
				"LspProgress", -- Add LSP progress events
				"LspAttach",
				"LspDetach",
			},
		},
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = {
			{ "filename", path= 1 }, -- { 'filetype' },
			{ navic_location },
		},
		lualine_x = { "lsp_status" },
		lualine_y = { "encoding", "fileformat" },
		lualine_z = { "location", "progress" },
	},
	inactive_sections = {
		lualine_a = {},
		lualine_b = {},
		lualine_c = { "filename" },
		lualine_x = { "location", "filetype" },
		lualine_y = {},
		lualine_z = {},
	},
	tabline = {},
	winbar = {},
	inactive_winbar = {},
	extensions = {},
})

-- LUASNIP
require("luasnip.loaders.from_vscode").lazy_load()

vim.g.vim_monokai_tasty_machine_tint = 1

-- vim.lsp.set_log_level("debug")
vim.opt.background = "dark" -- set this to dark or light
vim.cmd("colorscheme vim-monokai-tasty")

-- Force visible text in snacks picker (monokai doesn't define these)
vim.api.nvim_set_hl(0, "SnacksPickerDir", { fg = "#66D9EF", bold = true })
vim.api.nvim_set_hl(0, "SnacksPickerDirectory", { fg = "#66D9EF" })
vim.api.nvim_set_hl(0, "SnacksPickerFile", { fg = "#F8F8F2" })
vim.api.nvim_set_hl(0, "SnacksPickerSpecial", { fg = "#F92672" })

-- QFSearchInFiles
local function qf_unique_files()
  local qf = vim.fn.getqflist()
  local seen, files = {}, {}
  for _, e in ipairs(qf) do
    local fname = e.bufnr > 0 and vim.api.nvim_buf_get_name(e.bufnr) or e.filename
    if fname and fname ~= "" and not seen[fname] then
      seen[fname] = true
      table.insert(files, fname)
    end
  end
  return files
end

vim.api.nvim_create_user_command('QFSearchInFiles', function(opts)
  local pat = opts.fargs[1]
  local files = qf_unique_files()
  if #files == 0 then
    vim.notify('Quickfix has no files', vim.log.levels.WARN)
    return
  end
  -- Build an rg command that searches only those files
  local cmd = { 'rg', '--vimgrep', '-n', '-S', pat }
  vim.list_extend(cmd, files)
  local lines = vim.fn.systemlist(table.concat(cmd, ' '))
  vim.fn.setqflist({}, ' ', { title = 'rg in QF files: ' .. pat, lines = lines })
  vim.cmd('copen')
end, { nargs = 1 })

-- Symfony Latest Migration
 vim.api.nvim_create_user_command("LatestMigration", function()
  local pattern = "src/Migrations/Version*.php"
  local files = vim.fn.glob(pattern, 0, 1)

  if vim.tbl_isempty(files) then
    print("No migrations found")
    return
  end

  table.sort(files)

  local latest = files[#files]
  vim.cmd("edit " .. latest)
end, {})

-- Stupid Twig Space
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.twig",
  callback = function()
    vim.cmd([[%s/\%u00A0/ /ge]])
  end,
})

-- LATEST MIGRATION
local function open_latest_migration()
  local migrations_dir = vim.fs.joinpath(vim.uv.cwd(), 'src', 'Migrations')
  local stat = vim.uv.fs_stat(migrations_dir)
  if not stat or stat.type ~= 'directory' then
    vim.notify('src/Migrations directory not found', vim.log.levels.WARN)
    return
  end

  local files = {}
  local scandir = vim.uv.fs_scandir(migrations_dir)
  if not scandir then
    vim.notify('Could not scan src/Migrations', vim.log.levels.ERROR)
    return
  end

  repeat
    local name, typ = vim.uv.fs_scandir_next(scandir)
    if name and typ == 'file' then
      local file_path = vim.fs.joinpath(migrations_dir, name)
      local file_stat = vim.uv.fs_stat(file_path)
      if file_stat then
        table.insert(files, {
          path = file_path,
          mtime = file_stat.mtime.sec,
        })
      end
    end
  until not name

  if #files == 0 then
    vim.notify('No files found in src/Migrations', vim.log.levels.WARN)
    return
  end

  -- Sort by mtime descending (latest first)
  table.sort(files, function(a, b)
    return a.mtime > b.mtime
  end)

  vim.cmd.edit(vim.fn.fnameescape(files[1].path))
end

vim.keymap.set('n', '<leader>lm', open_latest_migration, {
  desc = 'Open latest file in src/Migrations',
})

-- FLUTTER
-- local dap = require('dap')
-- vim.keymap.set('n', '<Leader>db', function() vim.cmd("FlutterDebug") end, { desc = "Start Flutter Debug" })
-- vim.keymap.set('n', '<Leader>dr', function() vim.cmd("FlutterRestart") end, { desc = "Hot Restart" })
-- vim.keymap.set('n', '<Leader>dq', function() vim.cmd("FlutterQuit") end, { desc = "Quit Debug" })
-- vim.keymap.set("n", "<leader>hr", ":FlutterReload<CR>", { desc = "Flutter Hot Reload" })
-- dap.listeners.after.event_stopped["audio_hint"] = function()
--   os.execute("afplay /System/Library/Sounds/Ping.aiff &")
-- end


-- Breakpoints and Stepping
-- vim.keymap.set('n', '<Leader>tb', dap.toggle_breakpoint, { desc = "Toggle Breakpoint" })
-- vim.keymap.set('n', '<F5>', dap.continue, { desc = "Continue/Start" })
-- vim.keymap.set('n', '<F10>', dap.step_over, { desc = "Step Over" })
-- vim.keymap.set('n', '<F11>', dap.step_into, { desc = "Step Into" })
-- vim.keymap.set('n', '<F12>', dap.step_out, { desc = "Step Out" })

-- LSP
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = "Go to Definition" })

vim.keymap.set('n', 'gra', function()
    -- Get current 1-indexed row for Neovim API marks
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local line_length = #vim.api.nvim_get_current_line()

    -- Request code actions for the entire line range using { row, col } tuples
    vim.lsp.buf.code_action({
        range = {
            start = { row, 0 },
            ['end'] = { row, line_length }
        }
    })
end, { desc = "Code action (whole line)" })

-- DEBUG
vim.keymap.set('n', '<leader>r', function()
    vim.fn.jobstart('./debug-action.sh')
end, { noremap = true, silent = true, desc = 'Run cURL silently in background' })

