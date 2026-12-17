local g = vim.g
local o = vim.o


g.filetype_h               = 'c';
g.c_functions              = true
g.c_function_pointers      = true

g.mapleader                = ' '
g.maplocalleader           = '\\'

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

-- o.shada                  = ''
-- o.shadafile              = 'NONE'

o.updatetime               = 100

o.shortmess                = 'aoOstTCFu'

o.autocomplete             = _G.user_is_root
o.complete                 = '.,w,b,o'
o.completeopt              = 'menu,popup,menuone,noselect,fuzzy,preview'
o.pumheight                = 10

o.wildoptions              = 'pum,fuzzy'
o.wildmode                 = 'full:noselect'

o.foldenable               = false
-- o.foldmethod             = 'expr'
-- o.foldexpr               = vim.treesitter.foldexpr

o.cursorline               = true
o.number                   = true
o.relativenumber           = true
o.signcolumn               = 'yes:1'

o.termguicolors            = _G.is_terminal_emulator

o.winborder                = 'none'
o.fillchars                = 'eob: '

o.scrolloff                = 20
o.sidescrolloff            = 10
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
-- o.cinoptions               =
-- '>s,e0,n0,f0,{0,}0,^0,L-1,:s,=s,l0,b0,gs,hs,N0,E0,ps,ts,is,+s,c3,C0,/0,(2s,us,U0,w0,W0,k0,m0,j0,J0,)20,*70,#0,P0'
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
