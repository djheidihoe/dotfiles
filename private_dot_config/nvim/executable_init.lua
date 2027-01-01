-- Plugins still call vim.F.if_nil, which newer Neovim renamed to vim.nonnil.
-- Same function, so point the old name at it to avoid the deprecation message.
if vim.nonnil then
  vim.F.if_nil = vim.nonnil
end

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.keymap.set('n', '<leader>pv', vim.cmd.Ex, { desc = 'File explorer (netrw)' })

vim.opt.linebreak = true
vim.api.nvim_command 'set laststatus=3'
vim.api.nvim_command 'highlight WinSeparator guibg = None'
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.wrap = true

-- Windows: use Git Bash instead of cmd.exe for :!, :.!, :r ! and :terminal.
-- Found next to git.exe (Git\cmd\git.exe or Git\mingw64\bin\git.exe), so it is
-- never the WSL bash in System32. Without Git for Windows, cmd.exe stays.
local function git_bash()
  local git = vim.fn.exepath 'git'
  if git == '' then
    return nil
  end
  local dir = vim.fs.dirname(vim.fs.normalize(git))
  for _ = 1, 2 do
    dir = vim.fs.dirname(dir)
    local bash = dir .. '/bin/bash.exe'
    if vim.uv.fs_stat(bash) then
      return bash
    end
  end
  return nil
end
if vim.fn.has 'win32' == 1 then
  local bash = git_bash()
  if bash then
    vim.o.shell = '"' .. bash .. '"' -- quoted: the path has a space (Program Files)
    vim.o.shellcmdflag = '-c'
    vim.o.shellquote = ''
    vim.o.shellxquote = ''
    vim.o.shellredir = '>%s 2>&1'
    vim.o.shellpipe = '2>&1 | tee'
  end
end

-- Load ~/.bashrc (non-interactive part) for :! and :.! filters, when the shell is bash
local bashrc = vim.fs.normalize '~/.bashrc'
if vim.o.shell:match 'bash' and vim.uv.fs_stat(bashrc) then
  vim.env.BASH_ENV = bashrc
end

-- Save undo history
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv 'HOME' .. '/.vim/undodir'
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'
vim.opt.isfname:append '@-@'

vim.opt.colorcolumn = '80'

-- Decrease update time
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 5

-- Ask to save instead of failing, e.g. on :q with unsaved changes
vim.opt.confirm = true

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Rounded border on floating windows: K, signature help, completion docs, ...
vim.o.winborder = 'rounded'

-- Diagnostics: worst first, rounded float, and the full message pops up when
-- jumping with ]d and [d
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = true,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float { bufnr = bufnr, scope = 'cursor', focus = false }
    end,
  },
}

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- DJ keymaps here....
vim.api.nvim_set_keymap('n', '<F1>', ':lua CopyToClipboard()<CR>', { noremap = true, silent = true })
vim.api.nvim_set_keymap('n', '<F2>', ':make<CR>', { noremap = true })
vim.api.nvim_set_keymap('n', '<F3>', "I## <Space><ESC>\"=strftime('%Y-%m-%d')<CR>P", {})
vim.api.nvim_set_keymap('i', '<F3>', "## <C-R>=strftime('%Y-%m-%d')<Space> <CR>", {})
-- F4 is used
vim.api.nvim_set_keymap('n', '<F5>', ':set list!<CR>', {})
vim.api.nvim_set_keymap('n', '<F6>', ':setlocal spell! spelllang=en<CR>', {})
vim.api.nvim_set_keymap('n', '<F7>', ':setlocal spell! spelllang=de<CR>', {})

-- some nice conversions fom dec hex and binary
vim.api.nvim_set_keymap(
  'n',
  '<leader>cdb',
  ':let @c = printf("%b", expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'decimal to binary (also in register c)' }
)
vim.api.nvim_set_keymap(
  'n',
  '<leader>cdh',
  ':let @c = printf("%x", expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'decimal to hex (also in register c)' }
)
vim.api.nvim_set_keymap(
  'n',
  '<leader>chd',
  ':let @c = printf("%d", "0x" .. expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'hex to decimal (also in register c)' }
)
vim.api.nvim_set_keymap(
  'n',
  '<leader>chb',
  ':let @c = printf("%b", "0x" .. expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'hex to binary (also in register c)' }
)
vim.api.nvim_set_keymap(
  'n',
  '<leader>cbd',
  ':let @c = printf("%d", "0b" .. expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'binary to decimal (also in register c)' }
)
vim.api.nvim_set_keymap(
  'n',
  '<leader>cbh',
  ':let @c = printf("%x", "0b" .. expand("<cword>")) | echo @c <CR>',
  { noremap = true, silent = true, desc = 'binary to hex (also in register c)' }
)

vim.api.nvim_set_keymap('n', '<leader>ga', ':ascii<CR>', { noremap = true, silent = true, desc = 'Character code under cursor' })
vim.keymap.set('v', '<C-a>', '<C-a>gv')
vim.keymap.set('v', '<C-x>', '<C-x>gv')
vim.keymap.set('v', '<', '<gv')
vim.keymap.set('v', '>', '>gv')

-- Some stuff from Prime
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")
vim.keymap.set('n', 'J', 'mzJ`z')
vim.keymap.set('n', '<C-d>', '<C-d>zz')
vim.keymap.set('n', '<C-u>', '<C-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')
vim.keymap.set('x', '<leader>p', [["_dP]], { desc = 'Paste, keep the register' })
vim.keymap.set({ 'n', 'v' }, '<leader>y', [["+y]], { desc = 'Yank to system clipboard' })
vim.keymap.set('n', '<leader>Y', [["+Y]], { desc = 'Yank line to system clipboard' })
vim.keymap.set({ 'n', 'v' }, '<leader>d', [["_d]], { desc = 'Delete, keep the register' })

-- vim.keymap.set('n', 'Q', '<nop>')
-- vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")

-- quickfix. The other lists use nvim's own keys: [q ]q quickfix, [l ]l location
-- list, [b ]b buffers, [d ]d diagnostics. Capitals ([Q ]Q) go to the first / last.
vim.keymap.set('n', '<C-j>', '<cmd>cnext<CR>zz', { desc = 'next quickfix list' })
vim.keymap.set('n', '<C-k>', '<cmd>cprev<CR>zz', { desc = 'prev quickfix list' })

-- Ships with nvim. :Cfilter foo keeps matching quickfix entries, :Cfilter! foo
-- drops them, :colder goes back. :Lfilter does the same for the location list.
vim.cmd.packadd 'cfilter'

-- One key for the windows that pop up: closes them all, or opens quickfix if
-- there are none
local popups = { qf = true, help = true, man = true, checkhealth = true, trouble = true }
vim.keymap.set('n', '<leader>tq', function()
  local closed = false
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(win) and popups[vim.bo[vim.api.nvim_win_get_buf(win)].filetype] then
      closed = pcall(vim.api.nvim_win_close, win, false) or closed
    end
  end
  if not closed then
    vim.cmd 'botright copen'
  end
end, { desc = '[T]oggle [Q]uickfix, close help and other popups' })

vim.keymap.set('n', '<leader>x', '<cmd>!chmod +x %<CR>', { silent = true, desc = 'Make file executable' })
vim.keymap.set('n', '<leader>rs', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = '[R]eplace word in file' })

function CopyToClipboard()
  local source_register = '%'
  local content = vim.fn.getreg(source_register)
  vim.fn.setreg('+', content) -- not '*': on Linux that's the middle-click selection

  -- Display the echo message for 3 seconds
  local echo_message = 'Filename and path have been copied into system clipboard: ' .. content
  vim.api.nvim_echo({ { echo_message, 'MoreMsg' } }, true, {})
  vim.fn.timer_start(5000, function()
    vim.api.nvim_echo({}, false, {})
  end)
end

-- DJ keymap end

-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- :make (F2) is set up per language in after/ftplugin. Rust: nvim does it, this
-- makes it `cargo build`.
vim.g.cargo_makeprg_params = 'build'

-- Show the quickfix window after :make or :grep if there are results, close it
-- if there are none. The cursor stays in the code.
vim.api.nvim_create_autocmd('QuickFixCmdPost', {
  group = vim.api.nvim_create_augroup('open-quickfix', { clear = true }),
  pattern = '[^l]*',
  nested = true,
  callback = function()
    local win = vim.api.nvim_get_current_win()
    vim.cmd 'botright cwindow'
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_set_current_win(win)
    end
  end,
})

-- Open files where you left them
vim.api.nvim_create_autocmd('BufReadPost', {
  group = vim.api.nvim_create_augroup('last-position', { clear = true }),
  callback = function(event)
    local line = vim.api.nvim_buf_get_mark(event.buf, '"')[1]
    local is_commit = vim.bo[event.buf].filetype:match '^git' ~= nil
    if not is_commit and line > 1 and line <= vim.api.nvim_buf_line_count(event.buf) then
      vim.cmd 'normal! g`"'
    end
  end,
})

-- vim.g.grep_command = 'rg --vimgrep'
-- vim.g.grepprg = 'rg --vimgrep'

-- Flash yanked text. Nvim 0.13 renamed on_yank to hl_op; 0.12 only has on_yank.
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    local highlight = vim.hl.hl_op or vim.hl.on_yank
    highlight { higroup = 'IncSearch', timeout = 200 }
  end,
})

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins, you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.

require('lazy').setup({

  -- NOTE: Plugins can be added with a link (or for a github repo: 'owner/repo' link).
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  -- NOTE: Plugins can also be added by using a table,
  -- with the first argument being the link and the following
  -- keys can be used to configure plugin behavior/loading/etc.

  -- Here is a more advanced example where we pass configuration
  -- options to `gitsigns.nvim`. This is equivalent to the following lua:
  --    require('gitsigns').setup({ ... })
  --
  -- See `:help gitsigns` to understand what the configuration keys do
  { -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'
        -- In a diff, ]c and [c keep their built-in meaning
        vim.keymap.set('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { buffer = bufnr, desc = 'next git [c]hange' })
        vim.keymap.set('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { buffer = bufnr, desc = 'previous git [c]hange' })
      end,
    },
  },

  -- NOTE: Plugins can also be configured to run lua code when they are loaded.
  --
  -- This is often very useful to both group configuration, as well as handle
  -- lazy loading plugins that don't need to be loaded immediately at startup.
  --
  -- For example, in the following configuration, we use:
  --  event = 'VeryLazy'
  --
  -- which loads which-key after all the UI elements are loaded. Events can be
  -- normal autocommands events (:help autocomd-events).
  --
  -- Then, because we use the `config` key, the configuration only runs
  -- after the plugin has been loaded:
  --  config = function() ... end

  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VeryLazy', -- Sets the loading event to 'VeryLazy'
    config = function() -- This is the function that runs, AFTER loading
      require('which-key').setup {
        -- Names for the key groups. Groups without keymaps aren't shown.
        spec = {
          { '<leader>c', group = '[C]onvert number' },
          { '<leader>cb', group = 'from [b]inary' },
          { '<leader>cd', group = 'from [d]ecimal' },
          { '<leader>ch', group = 'from [h]ex' },
          { '<leader>g', group = '[G]it / character info' },
          { '<leader>o', group = '[O]bsidian' },
          { '<leader>p', group = '[P]roject files / SuperCollider' },
          { '<leader>r', group = '[R]eplace' },
          { '<leader>s', group = '[S]earch' },
          { '<leader>t', group = '[T]oggle' },
          { '<leader>w', group = '[W]orkspace' },
          { 'gr', group = 'LSP: references, rename, ...' },
        },
      }
      vim.keymap.set('n', '<leader>?', function()
        require('which-key').show { global = false }
      end, { desc = 'Keymaps of this buffer (LSP, git, ...)' })
    end,
  },

  -- NOTE: Plugins can specify dependencies.
  --
  -- The dependencies are proper plugin specifications as well - anything
  -- you do for a plugin at the top level, you can do for a dependency.
  --
  -- Use the `dependencies` key to specify the dependencies of a particular plugin

  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    event = 'VeryLazy',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'rafi/telescope-thesaurus.nvim',
      'nvim-telescope/telescope-symbols.nvim',
      { -- If encountering errors, see telescope-fzf-native README for install instructions
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` runs when the plugin is installed or updated, not at every start.
        -- With make: the plugin's Makefile. Without (Windows): zig cc, same flags.
        build = function(plugin)
          local cmd = { 'make' }
          if vim.fn.executable 'make' == 0 then
            local lib = vim.fn.has 'win32' == 1 and 'libfzf.dll' or 'libfzf.so'
            vim.fn.mkdir(plugin.dir .. '/build', 'p')
            cmd = {
              'zig',
              'cc',
              '-O3',
              '-Wall',
              '-fpic',
              '-std=gnu99',
              '-shared',
              'src/fzf.c',
              '-o',
              'build/' .. lib,
            }
          end
          local result = vim.system(cmd, { cwd = plugin.dir, text = true }):wait()
          if result.code ~= 0 then
            error(table.concat(cmd, ' ') .. ' failed:\n' .. result.stderr)
          end
        end,

        -- `cond`: only install and load it if it can be built (make or zig)
        cond = function()
          return vim.fn.executable 'make' == 1 or vim.fn.executable 'zig' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- Useful for getting pretty icons, but requires special font.
      --  If you already have a Nerd Font, or terminal set up with fallback fonts
      --  you can enable this
      -- { 'nvim-tree/nvim-web-devicons' }
    },
    config = function()
      -- Telescope is a fuzzy finder that comes with a lot of different things that
      -- it can fuzzy find! It's more than just a "file finder", it can search
      -- many different aspects of Neovim, your workspace, LSP, and more!
      --
      -- The easiest way to use telescope, is to start by doing something like:
      --  :Telescope help_tags
      --
      -- After running this command, a window will open up and you're able to
      -- type in the prompt window. You'll see a list of help_tags options and
      -- a corresponding preview of the help.
      --
      -- Two important keymaps to use while in telescope are:
      --  - Insert mode: <c-/>
      --  - Normal mode: ?
      --
      -- This opens a window that shows you all of the keymaps for the current
      -- telescope picker. This is really useful to discover what Telescope can
      -- do as well as how to actually do it!

      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      require('telescope').setup {
        -- You can put your default mappings / updates / etc. in here
        --  All the info you're looking for is in `:help telescope.setup()`
        --
        defaults = {
          mappings = {
            -- Move in the results while typing. After <Esc>, plain j and k work too.
            i = {
              ['<C-j>'] = 'move_selection_next',
              ['<C-k>'] = 'move_selection_previous',
            },
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      -- Enable telescope extensions, if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')
      pcall(require('telescope').load_extension, 'emoji')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

      -- Slightly advanced example of overriding default behavior and theme
      vim.keymap.set('n', '<leader>/', function()
        -- You can pass additional configuration to telescope to change theme, layout, etc.
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = '[/] Fuzzily search in current buffer' })

      -- Also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set('n', '<leader>s/', function()
        builtin.live_grep {
          grep_open_files = true,
          prompt_title = 'Live Grep in Open Files',
        }
      end, { desc = '[S]earch [/] in Open Files' })

      -- Shortcut for searching your neovim configuration files
      vim.keymap.set('n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for neovim
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      -- Brief Aside: **What is LSP?**
      --
      -- LSP is an acronym you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
      -- and elegantly composed help section, :help lsp-vs-treesitter

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself
          -- many times.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-T>.
          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          -- Find references for the word under your cursor.
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gh', '<cmd>lua vim.lsp.buf.signature_help()<CR>', '[g]o to signature [h]elp')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype definition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('gO', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

          -- Fuzzy find all the symbols in your current workspace
          --  Similar to document symbols, except searches over your whole project.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

          -- Built into nvim, no keymap needed here:
          --  grn rename, gra code action

          -- Opens a popup that displays documentation about the word under your cursor
          --  See `:help K` for why this keymap
          map('K', vim.lsp.buf.hover, 'Hover Documentation')

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- Types and parameter names shown in the code, off by default
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }, { bufnr = event.buf })
            end, '[T]oggle inlay [H]ints')
          end
        end,
      })

      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP Specification.
      --  When you add nvim-cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with nvim cmp, and then broadcast that to the servers.
      vim.lsp.config('*', { capabilities = require('cmp_nvim_lsp').default_capabilities() })

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      local servers = {
        clangd = {},
        gopls = {},
        pyright = {},
        rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Javascript and typescript
        ts_ls = {},

        lua_ls = {
          -- cmd = {...},
          -- filetypes { ...},
          -- capabilities = {},
          settings = {
            Lua = {
              runtime = { version = 'LuaJIT' },
              workspace = {
                checkThirdParty = false,
                -- Neovim's own Lua API. Add plugin paths here if you want them too.
                library = {
                  '${3rd}/luv/library',
                  vim.env.VIMRUNTIME,
                },
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu
      require('mason').setup { ui = { border = 'rounded', backdrop = 100 } }

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- Used to format lua code
        'ruff', -- Used to lint, format and sort imports in python
        'prettierd', -- Used to format javascript and typescript
      })
      -- Only what this machine can install. Install go, node or python later and
      -- the next start installs the rest.
      local py = vim.fn.has 'win32' == 1 and 'python' or 'python3'
      local needs = { gopls = 'go', pyright = 'npm', ts_ls = 'npm', prettierd = 'npm', ruff = py }
      ensure_installed = vim.tbl_filter(function(name)
        return not needs[name] or vim.fn.executable(needs[name]) == 1
      end, ensure_installed)
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      for name, config in pairs(servers) do
        vim.lsp.config(name, config)
      end

      -- Starts every server installed through Mason.
      -- stylua is left out because conform.nvim already runs it.
      require('mason-lspconfig').setup {
        automatic_enable = { exclude = { 'stylua' } },
      }
    end,
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    config = function(_, opts)
      require('conform').setup(opts)

      vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
        require('conform').format { async = true }
      end, { desc = '[F]ormat buffer or selection' })

      -- Format on save, on/off. Lasts until nvim is closed; <leader>f always works.
      vim.keymap.set('n', '<leader>tf', function()
        vim.g.disable_autoformat = not vim.g.disable_autoformat
        vim.notify('Format on save: ' .. (vim.g.disable_autoformat and 'off' or 'on'))
      end, { desc = '[T]oggle [F]ormat on save (everywhere)' })
      vim.keymap.set('n', '<leader>tF', function()
        vim.b.disable_autoformat = not vim.b.disable_autoformat
        vim.notify('Format on save, this buffer: ' .. (vim.b.disable_autoformat and 'off' or 'on'))
      end, { desc = '[T]oggle [F]ormat on save (this buffer)' })
    end,
    opts = {
      notify_on_error = false,
      -- conform's own formatters first, the language server if there are none
      default_format_opts = { lsp_format = 'fallback' },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return
        end
        return { timeout_ms = 500 }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        -- Conform can also run multiple formatters sequentially
        python = { 'ruff_organize_imports', 'ruff_format' },
        php = {},
        -- Use prettierd if it's available, otherwise prettier
        javascript = { 'prettierd', 'prettier', stop_after_first = true },
        javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
        typescript = { 'prettierd', 'prettier', stop_after_first = true },
        typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
      },
    },
  },

  { -- Autocompletion
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      -- Snippet Engine & its associated nvim-cmp source
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
      },
      'saadparwaiz1/cmp_luasnip',
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-nvim-lsp-signature-help',
      'hrsh7th/cmp-path',

      -- If you want to add a bunch of pre-configured snippets,
      --    you can use this plugin to help you. It even has snippets
      --    for various frameworks/libraries/etc. but you will have to
      --    set up the ones that are useful for you.
      'rafamadriz/friendly-snippets',
    },
    config = function()
      -- See `:help cmp`
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      luasnip.config.setup {}
      require('luasnip.loaders.from_vscode').lazy_load()

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },
        window = {
          completion = cmp.config.window.bordered { border = 'rounded' },
          documentation = cmp.config.window.bordered { border = 'rounded' },
        },

        mapping = cmp.mapping.preset.insert {
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-y>'] = cmp.mapping.confirm { select = true },
          ['<C-Space>'] = cmp.mapping.complete {},
          ['<C-l>'] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { 'i', 's' }),
          ['<C-h>'] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { 'i', 's' }),
        },
        sources = {
          { name = 'nvim_lsp' },
          { name = 'nvim_lsp_signature_help' },
          { name = 'luasnip' },
          { name = 'path' },
        },
      }
    end,
  },

  { -- You can easily change to a different colorscheme.
    -- Change the name of the colorscheme plugin below, and then
    -- change the command in the config to whatever the name of that colorscheme is
    --
    -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`
    'folke/tokyonight.nvim',
    lazy = false, -- make sure we load this during startup if it is your main colorscheme
    priority = 1000, -- make sure to load this before all the other start plugins
    config = function()
      require('tokyonight').setup {
        transparent = true, -- other groups show the Normal background set below
        styles = { comments = { italic = false }, sidebars = 'transparent', floats = 'transparent' },
        on_highlights = function(hl)
          hl.Normal.bg = '#1e1e1e'
          hl.NormalNC.bg = '#2e2e2e'
        end,
      }
      vim.cmd.colorscheme 'tokyonight-night'
    end,
  },

  -- Highlight todo, notes, etc in comments
  { 'folke/todo-comments.nvim', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },

  { -- Collection of various small independent plugins/modules
    'nvim-mini/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]parenthen
      --  - yiNq - [Y]ank [I]nside [N]ext [q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      --  - ciN" - [C]hange [I]nside [N]ext ["]quote
      -- Next/last use capitals: nvim's own an/in (visual mode) grow and shrink
      -- the selection by syntax node.
      require('mini.ai').setup {
        n_lines = 500,
        mappings = {
          around_next = 'aN',
          inside_next = 'iN',
          around_last = 'aL',
          inside_last = 'iL',
        },
      }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      require('mini.surround').setup()

      require('mini.align').setup()
      -- ... and there is more!
      --  Check out: https://github.com/nvim-mini/mini.nvim
    end,
  },

  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'master', -- the default 'main' branch is a rewrite without nvim-treesitter.configs
    build = ':TSUpdate',
    init = function()
      -- The master branch expects single nodes (`all = false`), but newer Neovim
      -- always passes lists of nodes. Unwrap them, or markdown highlighting crashes.
      local query = require 'vim.treesitter.query'
      for _, name in ipairs { 'add_predicate', 'add_directive' } do
        local add = query[name]
        query[name] = function(id, handler, opts)
          if type(opts) ~= 'table' or opts.all ~= false then
            return add(id, handler, opts)
          end
          return add(id, function(match, ...)
            local nodes = {}
            for capture, node in pairs(match) do
              nodes[capture] = type(node) == 'table' and node[#node] or node
            end
            return handler(nodes, ...)
          end, opts)
        end
      end
    end,
    config = function()
      -- [[ Configure Treesitter ]] See `:help nvim-treesitter`

      ---@diagnostic disable-next-line: missing-fields
      require('nvim-treesitter.configs').setup {
        ensure_installed = {
          'bash',
          'c',
          'diff',
          'html',
          'javascript',
          'jsdoc',
          'json',
          'jsonc',
          'lua',
          'luadoc',
          'luap',
          'markdown',
          'markdown_inline',
          'python',
          'query',
          'regex',
          'toml',
          'tsx',
          'typescript',
          'vim',
          'vimdoc',
          'yaml',
        },
        -- Autoinstall languages that are not installed
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      }

      -- There are additional nvim-treesitter modules that you can use to interact
      -- with nvim-treesitter. You should go explore a few and see what interests you:
      --
      --    - Incremental selection: Included, see :help nvim-treesitter-incremental-selection-mod
      --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
      --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
    end,
  },
  require 'kickstart.plugins.debug',
  require 'kickstart.plugins.indent_line',
  { import = 'custom.plugins' },
}, {
  -- No dimmed backdrop: winborder would draw a border around the whole screen
  ui = { border = 'rounded', backdrop = 100 },
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
