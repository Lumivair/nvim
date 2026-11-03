-- LUMIVAIR NVIM CONFIG
-- Set <space> as the leader key
-- See `:h mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '

-- OPTIONS
--
-- See `:h vim.o`
-- NOTE: You can change these options as you wish!
-- For more options, you can see `:h option-list`
-- To see documentation for an option, you can use `:h 'optionname'`, for example `:h 'number'`
-- (Note the single quotes)

vim.o.number = true -- Show line numbers in a column.

-- Sync clipboard between OS and Neovim. Schedule the setting after `UIEnter` because it can
-- increase startup-time. Remove this option if you want your OS clipboard to remain independent.
-- See `:h 'clipboard'`
vim.api.nvim_create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})


-- chat yap:
-- Neovide changes
-- Disable the squishy cursor trail/stretch
vim.g.neovide_cursor_trail_size = 0
-- Make the solid rectangle slide much faster
vim.g.neovide_cursor_animation_length = 0.05

-- Fill empty space with nothing instead of ~
vim.opt.fillchars = { eob = " " }

-- Make it so that comments don't continue for every line
vim.cmd("autocmd FileType * setlocal formatoptions-=cro")

-- CUSTOM KEYMAPS
vim.keymap.set('n', '<leader>n', '<cmd>enew<CR>', { desc = 'Open new empty buffer' })
-- Save file with Ctrl + S in Normal, Insert, and Visual modes
vim.keymap.set('n', '<C-s>', '<cmd>update<CR>', { desc = 'Save file' })
vim.keymap.set('i', '<C-s>', '<ESC><cmd>update<CR>a', { desc = 'Save file and resume insert' })
vim.keymap.set('v', '<C-s>', '<C-c><cmd>update<CR>gv', { desc = 'Save file' })

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.cursorline = true -- Highlight the line where the cursor is on.
vim.o.scrolloff = 10 -- Keep this many screen lines above/below the cursor.
vim.o.list = true -- Show <tab> and trailing spaces.

vim.opt.tabstop = 4      -- Number of spaces a <Tab> counts for
vim.opt.shiftwidth = 4   -- Number of spaces used for auto-indenting (e.g. when pressing >> or <<)
vim.opt.softtabstop = 4  -- Number of spaces inserted when you press <Tab> in insert mode
vim.opt.expandtab = true -- Converts tabs to spaces (recommended so formatting stays consistent everywhere)

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s). See `:h 'confirm'`
vim.o.confirm = true
vim.o.splitbelow = true -- horizontal splits (like the cmake terminal) open below, not above

vim.api.nvim_create_autocmd({'BufWinEnter', 'WinEnter'}, {
  callback = function()
    if vim.bo.buftype == 'terminal' then
      vim.schedule(function()
        -- Only enter insert mode if the cursor is STILL in the terminal
        -- after all background window jumps have finished
        if vim.bo.buftype == 'terminal' then
          vim.cmd('startinsert')
        end
      end)
    end
  end,
})

-- KEYMAPS
--
-- See `:h vim.keymap.set()`, `:h mapping`, `:h keycodes`

-- Use <Esc> to exit terminal mode
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

-- Map <A-j>, <A-k>, <A-h>, <A-l> to navigate between windows in any modes
vim.keymap.set({ 't', 'i' }, '<A-h>', '<C-\\><C-n><C-w>h')
vim.keymap.set({ 't', 'i' }, '<A-j>', '<C-\\><C-n><C-w>j')
vim.keymap.set({ 't', 'i' }, '<A-k>', '<C-\\><C-n><C-w>k')
vim.keymap.set({ 't', 'i' }, '<A-l>', '<C-\\><C-n><C-w>l')
vim.keymap.set({ 'n' }, '<A-h>', '<C-w>h')
vim.keymap.set({ 'n' }, '<A-j>', '<C-w>j')
vim.keymap.set({ 'n' }, '<A-k>', '<C-w>k')
vim.keymap.set({ 'n' }, '<A-l>', '<C-w>l')

-- copy paste functunality
-- Delete/change without overwriting the clipboard
for _, key in ipairs({ 'd', 'c', 'x', 's', 'D', 'C', 'X', 'S' }) do
  vim.keymap.set({ 'n', 'x' }, key, '"_' .. key, {
    desc = 'Delete without copying',
  })
  end

  -- Ctrl + X: cut selection to the OS clipboard
  vim.keymap.set('x', '<C-x>', '"+d', {
    desc = 'Cut selection to system clipboard',
  })


-- AUTOCOMMANDS (EVENT HANDLERS)
--
-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  callback = function()
    vim.hl.on_yank()
  end,
})

-- USER COMMANDS: DEFINE CUSTOM COMMANDS
--
-- See `:h nvim_create_user_command()` and `:h user-commands`

-- Create a command `:GitBlameLine` that print the git blame for the current line
vim.api.nvim_create_user_command('GitBlameLine', function()
  local line_number = vim.fn.line('.') -- Get the current line number. See `:h line()`
  local filename = vim.api.nvim_buf_get_name(0)
  print(vim.system({ 'git', 'blame', '-L', line_number .. ',+1', filename }):wait().stdout)
end, { desc = 'Print the git blame for the current line' })

-- PLUGINS
--
-- See `:h :packadd`, `:h vim.pack`

-- Add the "nohlsearch" package to automatically disable search highlighting after
-- 'updatetime' and when going to insert mode.
vim.cmd('packadd! nohlsearch')

-- Install third-party plugins via "vim.pack.add()".
vim.pack.add({
  -- Quickstart configs for LSP
  'https://github.com/neovim/nvim-lspconfig',
  -- Fuzzy picker
  'https://github.com/ibhagwan/fzf-lua',
  -- Autocompletion
  'https://github.com/nvim-mini/mini.completion',
  -- Enhanced quickfix/loclist
  'https://github.com/stevearc/quicker.nvim',
  -- Git integration
  'https://github.com/lewis6991/gitsigns.nvim',
  -- CUSTOM
  -- Required for file icons
  'https://github.com/nvim-tree/nvim-web-devicons',
  -- The file explorer sidebar
  'https://github.com/nvim-tree/nvim-tree.lua',
  -- Top bar
  'https://github.com/akinsho/bufferline.nvim',
  -- Leader keybind list
  'https://github.com/folke/which-key.nvim',
  -- Structural Syntax Highlighting
  'https://github.com/nvim-treesitter/nvim-treesitter',
  -- VSCode theme
  'https://github.com/Mofiqul/vscode.nvim',
  -- Cmake tools
  'https://github.com/nvim-lua/plenary.nvim',  -- dependency for cmake-tools.nvim
  'https://github.com/Civitasv/cmake-tools.nvim',
  -- Floating / Popup Terminal
  'https://github.com/akinsho/toggleterm.nvim',
})

require('fzf-lua').setup { fzf_colors = true }
require('mini.completion').setup({
  set_vim_settings = false, -- we set completeopt ourselves below
})

-- VSCode-style completion:
-- first match is pre-selected (not inserted), <Tab> accepts it,
-- <C-j>/<C-k> move through the list.
vim.o.completeopt = 'menuone,noinsert'
vim.opt.shortmess:append('c') -- silence "match 1 of 5" messages

local function completion_map(lhs, pum_key, fallback_key)
  vim.keymap.set('i', lhs, function()
    return vim.fn.pumvisible() == 1 and pum_key or fallback_key
  end, { expr = true, desc = 'Completion: ' .. lhs })
end

completion_map('<Tab>', '<C-y>', '<Tab>')  -- accept selected item
completion_map('<C-j>', '<C-n>', '<C-j>')  -- next item
completion_map('<C-k>', '<C-p>', '<C-k>')  -- previous item
require('quicker').setup {}
require('gitsigns').setup {}

-- CUSTOM PLUGIN
-- Set up theme first (important!)
require('vscode').setup({
  -- Alternatively set style in setup
  -- style = 'dark' (default), or 'light'
  transparent = false,
  italic_comments = true,
  underline_links = true,
  disable_nvimtree_bg = true, -- keeps nvim-tree bg matching your window
})
vim.cmd.colorscheme('vscode')
-- 1. Define the custom colors using a Hex code
-- 'bg' is the color of the cursor itself. 
-- 'fg' is the color of the text when the cursor is hovering over it.
vim.api.nvim_set_hl(0, "PinkCursor", { bg = "#ff00ff", fg = "#00ff00"} )
-- 2. Force the cursor to use this new highlight group
-- The 'a:' means apply this to ALL modes (Normal, Insert, Visual, etc.)
vim.opt.guicursor:append("a:PinkCursor")

-- Set up the icons
require('nvim-web-devicons').setup()

require('nvim-tree').setup({
  on_attach = function(bufnr)
    local api = require('nvim-tree.api')

    -- Load ALL the default keymaps first, so you don't lose anything else
    api.config.mappings.default_on_attach(bufnr)

    -- Then override the "cd into folder" action with your own key
    vim.keymap.set('n', '.', api.tree.change_root_to_node, {
      buffer = bufnr,
      desc = 'CD into folder under cursor',
    })
  end,
  view = {
    width = 30,
    side = "left",
  },
  renderer = {
    group_empty = true,
  },
})

-- Press Space + e to open/close the sidebar
vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { desc = 'Toggle File Explorer' })

-- =====================================================================
-- SAFE BUFFER CLOSING FUNCTION
-- =====================================================================
-- Natively mimics community plugins like vim-bbye without the bloat.
-- Swaps to the previous buffer *before* deleting the target so the window
-- layout (and bufferline/nvim-tree offset) stays perfectly intact.
local function safe_close_buffer(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local current_buf = vim.api.nvim_get_current_buf()
  
  -- If closing the buffer we're currently looking at, swap first
  if current_buf == bufnr then
    vim.cmd("bprevious")
    if current_buf == vim.api.nvim_get_current_buf() then
      vim.cmd("enew") -- If there's no previous buffer, open a blank one
    end
  end
  
  -- Delete the target buffer safely, wrapped in pcall to suppress errors 
  -- if you cancel the unsaved changes prompt
  pcall(function() vim.cmd("confirm bdelete " .. bufnr) end)
end

-- Configure bufferline (top tab bar)
require("bufferline").setup({
  options = {
    mode = "buffers",
    always_show_bufferline = true,
    show_buffer_close_icons = true,
    show_close_icon = false,
    color_icons = true,
    separator_style = "slant",

    custom_filter = function(buf)
      return vim.bo[buf].filetype ~= 'cmake_tools_terminal'
    end,

    offsets = {
      {
        filetype = "NvimTree",
        text = "File Explorer",
        text_align = "left",
        separator = true,
      },
    },
    
    close_command = safe_close_buffer,
    right_mouse_command = safe_close_buffer,
  },
  highlights = {
    separator          = { fg = "#252526" }, -- Matches inactive 'background' color
    separator_selected = { fg = "#252526" }, -- Matches active 'buffer_selected' color
    separator_visible  = { fg = "#252526" },
    offset_separator   = { bg = "#252526" },
  }
})

-- Navigate between open tabs
vim.keymap.set('n', '<Tab>', '<cmd>BufferLineCycleNext<CR>', { desc = 'Next tab' })
vim.keymap.set('n', '<S-Tab>', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Previous tab' })

-- Close current tab/buffer safely (Replaces the raw bdelete that was breaking layout)
vim.keymap.set('n', '<leader>x', safe_close_buffer, { desc = 'Close current tab safely' })

-- Configure Which-Key (the leader hint popup)
require("which-key").setup({
  preset = "helix", -- Options: "classic", "modern", "helix"
  delay = 0,        -- Milliseconds before the popup appears after pressing space

  triggers = {
    { "<leader>", mode = { "n", "v" } },
  },

  icons = {
    breadcrumb = "XXXXXXXXX", -- symbol used in the command line area that shows your path
    separator = "- ", -- symbol used between key and description
    group = "+",      -- symbol prepended to group names
  },
})


-- =====================================================================
-- LSP (LANGUAGE SERVER) CONFIGURATION
-- =====================================================================

-- 1. Enable clangd for C/C++ using the native Neovim 0.11+ API
vim.lsp.enable('clangd')
vim.lsp.enable('cmake')
vim.lsp.config('rust_analyzer', {})
vim.lsp.enable('rust_analyzer')

-- 2. Create keyboard shortcuts that ONLY activate when an LSP is running
vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
    local opts = { buffer = event.buf }
    
    -- Press 'gd' to jump to where a function/variable was defined
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = event.buf, desc = 'Go to definition' })
    
    -- Press 'K' (Shift+k) to open a hover window with documentation/types
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = event.buf, desc = 'Hover documentation' })
    
    -- Press '<leader>rn' to rename a variable across the entire file safely
    vim.keymap.set('n', '<leader>r', vim.lsp.buf.rename, { buffer = event.buf, desc = 'Rename symbol' })
  end, 
})


-- Configure Treesitter for rich C syntax highlighting
-- (new nvim-treesitter "main" branch API — old .configs.setup() is gone)
require('nvim-treesitter').install({ 'c', 'cmake', 'lua', 'python', 'vim', 'vimdoc', 'json', 'yaml', 'html', 'javascript', 'css', 'rust', })

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cmake', 'lua', 'python', 'vim', 'vimdoc', 'json', 'yaml', 'html', 'javascript', 'css', 'rust', },
  callback = function()
    vim.treesitter.start()
  end,
})

require('cmake-tools').setup({
  cmake_use_preset = false,        -- you're not using CMakePresets.json, this stops the repeated preset/kit prompts
  cmake_build_directory = "build", -- always ./build, not ./out/<variant>
  cmake_regenerate_on_save = true,

  cmake_runner = {
    name = "terminal",
    default_opts = {
      terminal = {
        name = "CMake Run",
        prefix_name = "[CMakeTools]: ",
        split_direction = "horizontal",
        split_size = 12,
        single_terminal_per_instance = true, -- reuse the same terminal window instead of stacking new ones
        single_terminal_per_tab = true,
        keep_terminal_static_location = true,
        auto_resize = true,
        focus = false, -- jump into the terminal once the program starts
        start_insert = false,
      },
    },
  },
})

vim.keymap.set({'n', 'i', 'v'}, '<F5>', '<cmd>CMakeRun<CR>', { desc = 'CMake: Build & Run' })
vim.keymap.set({'n', 't', 'i', 'v'}, '<C-t>', '<cmd>CMakeCloseRunner<CR>', { desc = 'CMake: Close Runner' })


-- Configure ToggleTerm
require("toggleterm").setup({
  open_mapping = [[<c-<>]], -- Press Ctrl+\ to open/close the popup terminal
  direction = 'horizontal',      -- Display as horizontal
  autochdir = true,
})

-- 2. Make `cd` inside the terminal change Neovim's working directory
vim.api.nvim_create_autocmd("TermRequest", {
  callback = function()
    local request = vim.v.termrequest
    if request and request:match("^\027]7;") then
      local dir = request:gsub("^\027]7;file://[^/]*", "")
      if vim.fn.isdirectory(dir) == 1 then
        vim.cmd.cd(dir)
      end
    end
  end,
})
