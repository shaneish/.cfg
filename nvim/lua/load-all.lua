-- %% simple deps
require('telescope')
-- require('telescope').load_extension('harpoon')
require('csvview').setup()
require('colorizer').setup()
local navbuddy = require("nvim-navbuddy")
vim.g.navic_silence = true

-- %% modularly defined deps
require('nvim-cmp-config')

-- %% leap
require('leap').add_default_mappings()
vim.api.nvim_create_autocmd( { 'BufEnter', 'VimEnter' }, {
    pattern = "*",
    callback = function(event)
      vim.keymap.set({'n', 'x', 'o'}, 's',  '<Plug>(leap-forward)')
    end,
})
vim.api.nvim_create_autocmd( { 'BufEnter', 'VimEnter' }, {
    pattern = "*",
    callback = function(event)
      vim.keymap.set({'n', 'x', 'o'}, 'S',  '<Plug>(leap-backward)')
    end,
})
require('leap.user').set_repeat_keys('<enter>', '<backspace>')

-- %% treesitter
local ts_langs = {
    'python',
    'comment',
    'lua',
    'rust',
    'go',
    'cpp',
    'typescript',
    'javascript',
    'vim',
    'vimdoc',
    'query',
    'markdown',
    'markdown_inline',
    'nim',
    'terraform',
    'zig',
    'bash',
    'zsh',
    'fish',
    'yaml',
    'json',
    'html',
    'typst',
    'toml',
    'sql',
}

require('nvim-treesitter').install(ts_langs):wait(300000)

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
    callback = function()
        pcall(vim.treesitter.start)
        pcall(function()
            vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            vim.wo[0][0].foldmethod = 'expr'
            vim.wo[0][0].foldlevel = 99
        end)
    end,
})

-- %% nvim.files
require('mini.files').setup()
local function toggle_minifiles()
  local MiniFiles = require("mini.files")
  if not MiniFiles.close() then
    local current_file = vim.api.nvim_buf_get_name(0)
    if current_file and current_file ~= "" then
      local current_dir = vim.fn.fnamemodify(current_file, ":h")
      MiniFiles.open(current_dir)
    else
      MiniFiles.open()
    end
  end
end
vim.keymap.set('n', '\\', toggle_minifiles, { silent = true })

-- %% eyeliner
require('eyeliner').setup({
  highlight_on_key = true, -- this must be set to true for dimming to work!
  dim = true
})
-- vim.api.nvim_set_hl(0, 'EyelinerPrimary', { italic = true, bold = true })
-- vim.api.nvim_set_hl(0, 'EyelinerSecondary', { italic = true, underdouble = true })
-- vim.g.clever_f_not_overwrites_standard_mappings = 1
-- vim.keymap.set(
--   {"n", "x", "o"},
--   "f",
--   function() 
--     require("eyeliner").highlight({ forward = true })
--     return "<Plug>(clever-f-f)"
--   end,
--   {expr = true}
-- )
-- vim.api.nvim_set_hl(0, 'EyelinerPrimary', { fg = lsp_bright, bold = true })
-- vim.api.nvim_set_hl(0, 'EyelinerSecondary', { fg = lsp, bold = true, underline = true })

-- %% glow
require('glow').setup({
    width = 240,
    height = 240,
    style = "dark",
    width_ration = 0.95,
    height_ration = 0.95,
    install_path = '/usr/bin/glow'
})

-- %% marks
require('marks').setup({
  default_mappings = true,
  builtin_marks = { ".", "<", ">", "^" },
  cyclic = true,
  force_write_shada = false,
  refresh_interval = 250,
  sign_priority = { lower=10, upper=15, builtin=8, bookmark=20 },
  excluded_filetypes = {},
  bookmark_0 = {
      sign = "⚑",
      virt_text = "bookmarks",
      annotate = false,
  },
  mappings = {
    set_next = "<C-f><C-n>",
    toggle = "<C-f><C-f>",
    next = "<C-f><C-j>",
    prev = "<C-f><C-k>",
    preview = "<C-f>p",
    annotate = "<C-f>o",
    next_bookmark = "<C-f><C-l>",
    prev_bookmark = "<C-f><C-h>",
    delete_line = "<C-f><C-d>",
    delete_buf = "<C-f><C-c>",
    delete_bookmark = "<C-f>x",
    set_bookmark0 = "<C-f>0",
    set_bookmark1 = "<C-f>1",
    set_bookmark2 = "<C-f>2",
    set_bookmark3 = "<C-f>3",
    set_bookmark4 = "<C-f>4",
    set_bookmark5 = "<C-f>5",
    set_bookmark6 = "<C-f>6",
    set_bookmark7 = "<C-f>7",
    set_bookmark8 = "<C-f>8",
    set_bookmark9 = "<C-f>9",
  }
})
vim.keymap.set("n", "<C-f>lb", "<cmd>MarksListBuf<CR>")
vim.keymap.set("n", "<C-f>lg", "<cmd>MarksListGlobal<CR>")
vim.keymap.set("n", "<C-f>ls", "<cmd>MarksListAll<CR>")
vim.keymap.set("n", "<C-f>ll", "<cmd>BookmarksListAll<CR>")

-- %% smartcolumn
require("smartcolumn").setup({
    colorcolumn = 110,
    limit_to_window = true,
})

-- %% diagnostics
local severity = vim.diagnostic.severity
local diagnostics_active = 2

vim.diagnostic.config({
    -- underline = false,
    -- virtual_text = {
    --     prefix = '!',
    -- },
    virtual_text = false,
    virtual_lines = {
        current_line = true,
    },
    signs = {
        text = {
            [severity.ERROR] = "X",
            [severity.WARN] = "!",
            [severity.HINT] = "•",
            [severity.INFO] = "•",
        },
        numhl = {
            [severity.ERROR] = "DiagnosticSignError",
            [severity.WARN] = "DiagnosticSignWarn",
            [severity.HINT] = "DiagnosticSignHint",
            [severity.INFO] = "DiagnosticSignInfo",
        },
    },
})

local function cycle_diagnostics()
  diagnostics_active = (diagnostics_active + 1) % 3
  if diagnostics_active == 1 then
    vim.diagnostic.config({
        virtual_lines = true,
      })
    vim.diagnostic.show()
  elseif diagnostics_active == 2 then
    vim.diagnostic.config({
        virtual_lines = {
            current_line = true,
        },
      })
    vim.diagnostic.show()
  else
    vim.diagnostic.hide()
  end
end

vim.keymap.set('n', '<leader>eh', vim.diagnostic.open_float, { silent = true })
vim.keymap.set('n', '<leader>ek', function() vim.diagnostic.jump({ count = -1 }) end, { silent = true })
vim.keymap.set('n', '<leader>ej', function() vim.diagnostic.jump({ count = 1 }) end, { silent = true })
vim.keymap.set('n', '<leader>el', vim.diagnostic.setloclist, { silent = true })
vim.keymap.set('n', '<leader>et', function()
    cycle_diagnostics()
end)

-- %% lsp
local servers = { "lua_ls", "vimls", "rust_analyzer", "zls", "basedpyright", "gopls", "ruff", "terraformls", "tflint", "sqlls", "tinymist", "bashls" }
local capabilities = require('cmp_nvim_lsp').default_capabilities(vim.lsp.protocol.make_client_capabilities())
vim.lsp.config('*', { capabilities = capabilities })

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local bufnr = ev.buf
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        vim.bo[bufnr].omnifunc = 'v:lua.vim.lsp.omnifunc'
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        local function nmap(lhs, rhs)
            vim.keymap.set('n', lhs, rhs, { buffer = bufnr, silent = true })
        end
        -- See `:help vim.lsp.*` for documentation on any of the below functions
        nmap('<leader>gD', vim.lsp.buf.declaration)
        nmap('<leader>gh', vim.lsp.buf.hover)
        nmap('<leader>gd', vim.lsp.buf.definition)
        nmap('<leader>gi', vim.lsp.buf.implementation)
        nmap('<leader>gs', vim.lsp.buf.signature_help)
        nmap('<leader>gfa', vim.lsp.buf.add_workspace_folder)
        nmap('<leader>gfr', vim.lsp.buf.remove_workspace_folder)
        nmap('<leader>gfl', function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end)
        nmap('<leader>gT', vim.lsp.buf.type_definition)
        nmap('<leader>gR', vim.lsp.buf.rename)
        nmap('<leader>gc', vim.lsp.buf.code_action)
        nmap('<leader>gr', vim.lsp.buf.references)
        nmap('<leader><leader>f', function() vim.lsp.buf.format() end)
        nmap('<leader>gS', vim.lsp.buf.signature_help)
        nmap('<leader>gt' , function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end)
        if client and client.server_capabilities.documentSymbolProvider then
            navbuddy.attach(client, bufnr)
        end
        if client and client.supports_method("textDocument/inlayHint") then
          vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        end
    end,
})

require('mason').setup({
    ui = {
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗"
        }
    }
})

require('mason-lspconfig').setup({
    ensure_installed = servers,
    automatic_enable = false, -- servers are enabled explicitly below
})

vim.lsp.enable(servers)

-- %% lean (lean.nvim starts the server itself; don't add leanls to `servers`)
vim.g.lean_config = { mappings = true }

-- %% special lsps
vim.lsp.config("tinymist", {
  settings = {
    formatterMode = "typstyle",
    exportPdf = "onType",
    semanticTokens = "disable"
  }
})

-- %% tab / buffer stuff
vim.g.barbar_auto_setup = false -- disable auto-setup
require'barbar'.setup {
  -- WARN: do not copy everything below into your config!
  --       It is just an example of what configuration options there are.
  --       The defaults are suitable for most people.

  -- Enable/disable animations
  animation = false,

  -- Automatically hide the tabline when there are this many buffers left.
  -- Set to any value >=0 to enable.
  auto_hide = false,

  -- Enable/disable current/total tabpages indicator (top right corner)
  tabpages = true,

  -- Enables/disable clickable tabs
  --  - left-click: go to buffer
  --  - middle-click: delete buffer
  clickable = true,

  -- Excludes buffers from the tabline
  exclude_ft = {},
  exclude_name = {},

  -- A buffer to this direction will be focused (if it exists) when closing the current buffer.
  -- Valid options are 'left' (the default), 'previous', and 'right'
  focus_on_close = 'left',

  -- Hide inactive buffers and file extensions. Other options are `alternate`, `current`, and `visible`.
  -- hide = {extensions = false, inactive = false},

  -- Disable highlighting alternate buffers
  highlight_alternate = true,

  -- Disable highlighting file icons in inactive buffers
  highlight_inactive_file_icons = true,
  highlight_inactive = true,

  -- Enable highlighting visible buffers
  highlight_visible = true,

  icons = {
    -- Configure the base icons on the bufferline.
    -- Valid options to display the buffer index and -number are `true`, 'superscript' and 'subscript'
    buffer_index = true,
    buffer_number = false,
    button = '',
    -- Enables / disables diagnostic symbols
    -- diagnostics = {
    --   [vim.diagnostic.severity.ERROR] = {enabled = true, icon = 'ﬀ'},
    --   [vim.diagnostic.severity.WARN] = {enabled = false},
    --   [vim.diagnostic.severity.INFO] = {enabled = false},
    --   [vim.diagnostic.severity.HINT] = {enabled = true},
    -- },
    -- gitsigns = {
    --   added = {enabled = true, icon = '+'},
    --   changed = {enabled = true, icon = '~'},
    --   deleted = {enabled = true, icon = '-'},
    -- },
    filetype = {
      -- Sets the icon's highlight group.
      -- If false, will use nvim-web-devicons colors
      custom_colors = false,

      -- Requires `nvim-web-devicons` if `true`
      enabled = true,
    },
    -- separator = {left = '▎', right = ''},

    -- If true, add an additional separator at the end of the buffer list
    separator_at_end = true,

    -- Configure the icons on the bufferline when modified or pinned.
    -- Supports all the base icon options.
    modified = {button = '●'},
    pinned = {button = '', filename = true},

    -- Use a preconfigured buffer appearance— can be 'default', 'powerline', or 'slanted'
    preset = 'slanted',

    -- Configure the icons on the bufferline based on the visibility of a buffer.
    -- Supports all the base icon options, plus `modified` and `pinned`.
    alternate = {button = '×', buffer_index = true},
    current = {buffer_index = true},
    inactive = {button = '×', buffer_index = true},
    visible = {buffer_index = true},
  },

  -- If true, new buffers will be inserted at the start/end of the list.
  -- Default is to insert after current buffer.
  insert_at_end = false,
  insert_at_start = false,

  -- Sets the maximum padding width with which to surround each tab
  maximum_padding = 1,

  -- Sets the minimum padding width with which to surround each tab
  minimum_padding = 1,

  -- Sets the maximum buffer name length.
  maximum_length = 30,

  -- Sets the minimum buffer name length.
  minimum_length = 0,

  -- If set, the letters for each buffer in buffer-pick mode will be
  -- assigned based on their name. Otherwise or in case all letters are
  -- already assigned, the behavior is to assign letters in order of
  -- usability (see order below)
  semantic_letters = true,

  -- Set the filetypes which barbar will offset itself for
  sidebar_filetypes = {
    -- Use the default values: {event = 'BufWinLeave', text = '', align = 'left'}
    NvimTree = true,
    -- Or, specify the text used for the offset:
    undotree = {
      text = 'undotree',
      align = 'center', -- *optionally* specify an alignment (either 'left', 'center', or 'right')
    },
    -- Or, specify the event which the sidebar executes when leaving:
    ['neo-tree'] = {event = 'BufWipeout'},
    -- Or, specify all three
    Outline = {event = 'BufWinLeave', text = 'symbols-outline', align = 'right'},
  },

  -- New buffer letters are assigned in this order. This order is
  -- optimal for the qwerty keyboard layout but might need adjustment
  -- for other layouts.
  letters = 'asdfjkl;ghnmxcvbziowerutyqpASDFJKLGHNMXCVBZIOWERUTYQP',

  -- Sets the name of unnamed buffers. By default format is "[Buffer X]"
  -- where X is the buffer number. But only a static string is accepted here.
  no_name_title = nil,

  -- sorting options
  sort = {
    -- tells barbar to ignore case differences while sorting buffers
    ignore_case = true,
  },
}
vim.keymap.set('n', '<C-b><C-g>', '<cmd>BufferPick<CR>', { remap = true })
vim.keymap.set('n', '<C-b><C-p>', '<cmd>BufferPin<CR>', { remap = true })
vim.keymap.set('n', '<C-b><C-b>', '<cmd>BufferGotoPinned 1<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-u>', '<cmd>BufferRestore<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-e>', '<cmd>BufferClose<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-o>', '<cmd>BufferCloseAllButCurrent<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-p>', '<cmd>BufferCloseAllButCurrentOrPinned<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-h>', '<cmd>BufferCloseBuffersLeft<CR>', { remap = true })
vim.keymap.set('n', '<C-e><C-l>', '<cmd>BufferCloseBuffersRight<CR>', { remap = true })
vim.keymap.set('n', '<C-b>od', '<cmd>BufferOrderByDirectory<CR>', { remap = true })
vim.keymap.set('n', '<C-b>on', '<cmd>BufferOrderByName<CR>', { remap = true })
vim.keymap.set('n', '<C-b>ol', '<cmd>BufferOrderByLanguage<CR>', { remap = true })
vim.keymap.set('n', '<C-b>ow', '<cmd>BufferOrderByWindowNumber<CR>', { remap = true })
vim.keymap.set('n', '<C-b>ob', '<cmd>BufferOrderByBufferNumber<CR>', { remap = true })
vim.keymap.set('n', '<C-b><C-l>', '<cmd>BufferMoveNext<CR>', { remap = true })
vim.keymap.set('n', '<C-b><C-h>', '<cmd>BufferMovePrevious<CR>', { remap = true })
vim.keymap.set('n', '<Tab>', '<cmd>BufferNext<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<S-Tab>', '<cmd>BufferPrevious<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-1>', '<Cmd>BufferGoto 1<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-2>', '<Cmd>BufferGoto 2<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-3>', '<Cmd>BufferGoto 3<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-4>', '<Cmd>BufferGoto 4<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-5>', '<Cmd>BufferGoto 5<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-6>', '<Cmd>BufferGoto 6<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-7>', '<Cmd>BufferGoto 7<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-8>', '<Cmd>BufferGoto 8<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-9>', '<Cmd>BufferGoto 9<CR>', { remap = true, silent = true })
vim.keymap.set('n', '<A-0>', '<Cmd>BufferLast<CR>', { remap = true, silent = true })



-- %% simple rg implementation
require("brook").setup({
  -- dependencies = {
  --   -- Recommended for context preview and result filtering.
  --   -- See: https://github.com/kevinhwang91/nvim-bqf
  --   { 'kevinhwang91/nvim-bqf', optional = true },
  -- },
  cmd = {
    'Rg',
    'RgStop',
    'RgRepeat',
  },
  keys = {
    { '<leader>g', mode = 'n', desc = 'Search for current word with ripgrep' },
    { '<leader>g', mode = 'x', desc = 'Search for visual selection with ripgrep' },
    { '<leader>/', mode = 'n', desc = 'Open ripgrep prompt' },
    { '<leader>G', mode = 'n', desc = 'Stop ripgrep search' },
    { '<leader>r', mode = 'n', desc = 'Repeat last ripgrep search' },
  },

  -- Defaults: only specify the fields you want to customise; if you are happy
  -- with the defaults, you only need to set `opts = {}`
  opts = {
    -- Keymaps (set to false to disable)
    keymap_cword  = '<leader>g',
    keymap_visual = '<leader>g',
    keymap_prompt = '<leader>/',
    keymap_stop   = '<leader>G',
    keymap_repeat = '<leader>r',

    -- Result limits
    max_results       = 1000, -- default 1,000; see note below
    max_preview_chars = 200,  -- 100-500

    -- Performance tuning
    -- (larger batches and lower throttling increase speed but can cause UI stutter)
    max_batch_size    = 100, -- results per quickfix update, 10-200
    flush_throttle_ms = 10,  -- delay between updates (0 to disable)

    -- Advanced performance tuning
    -- (for ultra-large number of results, emitted by ripgrep at exceptionally high rate)
    drain_phase_max_batch_size    = 500,  -- defaults to 5x max_batch_size
    drain_phase_flush_throttle_ms = 5,    -- defaults to 1/2 of flush_throttle_ms

    -- Quickfix window
    qf_open        = true,
    qf_auto_resize = true,
    qf_win_height  = 10,

    -- 'one-line-per-match' (default) or 'unique-lines'
    output_format = 'one-line-per-match',

    -- Populate search register for n/N navigation and :cfdo substitutions
    set_search_register = true,

    -- See "Quoting" below. 'literal' (default) treats single and double
    -- quotes literally, the same way. Set 'posix' to reproduce real shell
    -- escaping rules instead, so a command round-trips exactly with your shell.
    quoting_mode = 'literal',
  },
})

-- %% aerial
-- require("aerial").setup({
--   on_attach = function(bufnr)
--     vim.keymap.set("n", "U", "<cmd>AerialPrev<CR>", { buffer = bufnr })
--     vim.keymap.set("n", "D", "<cmd>AerialNext<CR>", { buffer = bufnr })
--     vim.api.nvim_set_hl(0, 'AerialLineClass', { bold = true })
--     vim.api.nvim_set_hl(0, 'AerialLineFunction', { bold = true })
--     vim.api.nvim_set_hl(0, 'AerialLineNormal', { bold = true })
--     vim.api.nvim_set_hl(0, 'AerialLine', { bold = true })
--     vim.api.nvim_set_hl(0, 'AerialLineNC', { bold = true })
--   end,
--   highlight_on_hover = true,
--   highlight_on_jump = 300,
--   show_guides = true,
-- })
-- vim.api.nvim_set_hl(0, 'ArialLine', { fg = lsp, bold = true })
-- vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>")
-- vim.keymap.set("n", "<leader><leader>a", "<cmd>AerialNavToggle<CR>")

-- %% metals lsp
local function jvmish(on_attach_params)
  local metals_config = require("metals").bare_config()
  local nvim_metals_group = vim.api.nvim_create_augroup("nvim-metals", { clear = true })
  metals_config.on_attach = on_attach_params
  vim.api.nvim_create_autocmd("FileType", {
    pattern = { "scala", "sbt", "java" },
    callback = function()
      require("metals").initialize_or_attach(metals_config)
    end,
    group = nvim_metals_group,
  })
end

-- %% copilot chat
require("CopilotChat").setup()
vim.keymap.set("n", "<leader><leader>c", ":CopilotChatToggle<CR>")

-- %% cursor agent
-- require("cursor-agent").setup({
--   args = {
--     "--workspace", ".",
--   }
-- })

-- %% folds
-- vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
-- vim.opt.foldlevel = 1
-- vim.opt.foldmethod = "expr"

-- require("origami").setup {
--   useLspFoldsWithTreesitterFallback = true,
--   pauseFoldsOnSearch = true,
--   foldtext = {
--     enabled = true,
--     padding = 3,
--     lineCount = {
--       template = vim.opt.commentstring:get() .. " lines - %d", -- `%d` is replaced with the number of folded lines
--       hlgroup = "Comment",
--     },
--     diagnosticsCount = true, -- uses hlgroups and icons from `vim.diagnostic.config().signs`
--     gitsignsCount = true, -- requires `gitsigns.nvim`
--   },
--   autoFold = {
--     enabled = false,
--     kinds = { "comment", "imports" }, ---@type lsp.FoldingRangeKind[]
--   },
--   foldKeymaps = {
--     setup = true, -- modifies `h`, `l`, and `$`
--     hOnlyOpensOnFirstColumn = false,
--   },
-- }

-- %% archived

-- %% lualine
-- require('lualine').setup {
--     options = {
--         icons_enabled = true,
--         theme = 'auto',
--         component_separators = { left = '', right = ''},
--         --component_separators = { left = '╲', right = '╱' },
--         section_separators = { left = '', right = ''},
--         --section_separators = { left = '', right = '' },
--         disabled_filetypes = { 'NvimTree' },
--         always_divide_middle = true,
--         globalstatus = false,
--     },
--     sections = {
--         lualine_a = {'mode'},
--         lualine_b = {'branch', 'diff', 'diagnostics'},
--         lualine_c = {'filename'},
--         lualine_x = {'encoding', 'fileformat'},
--         lualine_y = {'filetype'},
--     },
--     inactive_sections = {
--         lualine_a = {},
--         lualine_b = {},
--         lualine_c = {'filename'},
--         lualine_x = {'filetype'},
--         lualine_y = {},
--         lualine_z = {}
--     },
--     tabline = {},
--     extensions = {}
-- }

-- %% multicursor
-- local mc = require("multicursor-nvim")
-- mc.setup()
-- vim.keymap.set("n", "<c-leftmouse>", mc.handleMouse)
-- vim.keymap.set("n", "<c-leftdrag>", mc.handleMouseDrag)
-- vim.keymap.set("n", "<c-leftrelease>", mc.handleMouseRelease)
-- vim.keymap.set({"n", "x"}, "<leader>m", mc.toggleCursor)
-- -- Pressing `gaip` will add a cursor on each line of a paragraph.
-- vim.keymap.set("n", "ga", mc.addCursorOperator)
-- -- Clone every cursor and disable the originals.
-- vim.keymap.set({"n", "x"}, "<leader>mdc", mc.duplicateCursors)
-- -- Align cursor columns.
-- vim.keymap.set("n", "<leader>ma", mc.alignCursors)
-- -- Split visual selections by regex.
-- vim.keymap.set("x", "<leader>ms", mc.splitCursors)
-- -- match new cursors within visual selections by regex.
-- vim.keymap.set("x", "M", mc.matchCursors)
-- -- bring back cursors if you accidentally clear them
-- vim.keymap.set("n", "<leader>mgv", mc.restoreCursors)
-- -- Add a cursor for all matches of cursor word/selection in the document.
-- vim.keymap.set({"n", "x"}, "<leader>mA", mc.matchAllAddCursors)
-- -- Rotate the text contained in each visual selection between cursors.
-- vim.keymap.set("x", "<leader>mt", function() mc.transposeCursors(4) end)
-- vim.keymap.set("x", "<leader>mT", function() mc.transposeCursors(2) end)
-- -- Append/insert for each line of visual selections.
-- -- Similar to block selection insertion.
-- vim.keymap.set("x", "I", mc.insertVisual)
-- vim.keymap.set("x", "A", mc.appendVisual)
-- -- Increment/decrement sequences, treating all cursors as one sequence.
-- vim.keymap.set({"n", "x"}, "<leader>mi", mc.sequenceIncrement)
-- vim.keymap.set({"n", "x"}, "<leader>md", mc.sequenceDecrement)
-- -- Add a cursor and jump to the next/previous search result.
-- vim.keymap.set("n", "<leader>/n", function() mc.searchAddCursor(1) end)
-- vim.keymap.set("n", "<leader>/N", function() mc.searchAddCursor(-1) end)
-- -- Jump to the next/previous search result without adding a cursor.
-- vim.keymap.set("n", "<leader>/s", function() mc.searchSkipCursor(1) end)
-- vim.keymap.set("n", "<leader>/S", function() mc.searchSkipCursor(-1) end)
-- -- Add a cursor to every search result in the buffer.
-- vim.keymap.set("n", "<leader>m/A", mc.searchAllAddCursors)
-- -- Pressing `<leader>miwap` will create a cursor in every match of the
-- -- string captured by `iw` inside range `ap`.
-- -- This action is highly customizable, see `:h multicursor-operator`.
-- vim.keymap.set({"n", "x"}, "<leader><leader>m", mc.operator)
-- -- Mappings defined in a keymap layer only apply when there are
-- -- multiple cursors. This lets you have overlapping mappings.
-- mc.addKeymapLayer(function(layerSet)
-- 
--     -- Select a different cursor as the main one.
--     layerSet({"n", "x"}, "<left>", mc.prevCursor)
--     layerSet({"n", "x"}, "<right>", mc.nextCursor)
-- 
--     -- Delete the main cursor.
--     layerSet({"n", "x"}, "<leader>x", mc.deleteCursor)
-- 
--     -- Enable and clear cursors using escape.
--     layerSet("n", "<esc>", function()
--         if not mc.cursorsEnabled() then
--             mc.enableCursors()
--         else
--             mc.clearCursors()
--         end
--     end)
-- end)
-- 

-- %% symbols outline
-- require("symbols-outline").setup()
-- vim.keymap.set("n", "<leader>s", "<cmd>SymbolsOutline<CR>")


