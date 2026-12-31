local g = vim.g
local o = vim.o


g.mapleader                = ' '
g.maplocalleader           = '\\'

g.filetype_h               = 'c'
g.c_functions              = true
g.c_function_pointers      = true

g.loaded_node_provider     = 0
g.loaded_perl_provider     = 0
g.loaded_python3_provider  = 0
g.loaded_ruby_provider     = 0

g.editorconfig             = false
g.loaded_nvim_dir_plugin   = not _G.user_is_root and 1 or nil
g.loaded_netrw             = 1
g.loaded_shada_plugin      = 1
g.loaded_gzip              = 1
g.loaded_tar               = 1
g.loaded_tarPlugin         = 1
g.loaded_tutor_mode_plugin = 1
g.loaded_zipPlugin         = 1
g.loaded_nvim_zip_plugin   = 1
g.loaded_spellfile_plugin  = 1

o.updatetime               = 100

o.shortmess                = 'aoOstTCFu'

o.winborder                = 'single'

o.autocomplete             = true
o.wildoptions              = 'pum,fuzzy'
o.wildmode                 = 'full:longest:noinsert'
o.complete                 = '.,w,b,o'
o.completeopt              = 'fuzzy,menu,menuone,noinsert,popup,preselect,preview'
o.pumheight                = 10
o.pummaxwidth              = 50
o.pumborder                = o.winborder

o.foldenable               = false
-- o.foldmethod             = 'expr'
-- o.foldexpr               = vim.treesitter.foldexpr

o.cursorline               = true
o.number                   = true
o.relativenumber           = true
o.signcolumn               = 'yes:1'

o.termguicolors            = _G.is_terminal_emulator

o.fillchars                = 'eob: '

o.scrolloff                = 20
o.sidescrolloff            = 20
o.splitbelow               = true
o.splitright               = true

o.clipboard                = 'unnamedplus'
o.swapfile                 = false
o.undofile                 = true
o.history                  = 1000

o.expandtab                = true
o.tabstop                  = 4
o.softtabstop              = 4
o.shiftwidth               = 4

o.breakindent              = true
o.smartindent              = true
o.cindent                  = true
o.formatoptions            = 'tcqnj'
o.wrap                     = false
o.syntax                   = 'ON'

o.mouse                    = 'a'
o.ignorecase               = true
o.smartcase                = true
o.inccommand               = 'split'
-- o.confirm                  = true
-- o.timeoutlen               = 400
o.splitkeep                = 'screen'
