vim.opt.foldenable = false
vim.g.no_plugin_maps = true

local set = require('utils').keys.set
local treesitter = require('nvim-treesitter')
local repeat_move = require('nvim-treesitter-textobjects.repeatable_move')
local select_textobject = require('nvim-treesitter-textobjects.select').select_textobject
local move = require('nvim-treesitter-textobjects.move')

local parsers = {
    'bash',
    'c',
    'cmake',
    'cpp',
    'lua',
    'make',
    'markdown',
    'markdown_inline',
    'python',
    'query',
    'rust',
    'vim',
    'vimdoc',
}


treesitter.install(parsers)
require('nvim-treesitter-textobjects').setup({
    select = {
        lookahead = true,
        selection_modes = {
            ['@parameter.outer'] = 'v',
            ['@function.outer'] = 'V',
            ['@class.outer'] = 'V',
        },
    },
    move = {
        set_jumps = true,
    },
})

-- Repeat movement with ; and ,
-- ensure ; goes forward and , goes backward regardless of the last direction
set({ 'n', 'x', 'o' }, ';', repeat_move.repeat_last_move_next)
set({ 'n', 'x', 'o' }, ',', repeat_move.repeat_last_move_previous)

-- vim way: ; goes to the direction you were moving.
-- vim.keymap.set({ 'n', 'x', 'o' }, ';', ts_repeat_move.repeat_last_move)
-- vim.keymap.set({ 'n', 'x', 'o' }, ',', ts_repeat_move.repeat_last_move_opposite)

-- Optionally, make builtin f, F, t, T also repeatable with ; and ,
set({ 'n', 'x', 'o' }, 'f', repeat_move.builtin_f_expr, { expr = true })
set({ 'n', 'x', 'o' }, 'F', repeat_move.builtin_F_expr, { expr = true })
set({ 'n', 'x', 'o' }, 't', repeat_move.builtin_t_expr, { expr = true })
set({ 'n', 'x', 'o' }, 'T', repeat_move.builtin_T_expr, { expr = true })

vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
        if not require('utils').treesitter.lang_for(parsers, args.match) then return end
        if not pcall(vim.treesitter.start) then return end
        vim.wo[0][0].foldexpr = vim.treesitter.foldexpr
        vim.wo[0][0].foldmethod = 'expr'
        vim.bo.indentexpr = treesitter.indentexpr

        local buf = args.buf
        local to = 'textobjects'

        set({ 'x', 'o' }, 'am', function()
            select_textobject('@function.outer', to)
        end, { buf = buf, desc = 'TS: Function outer', })
        set({ 'x', 'o' }, 'im', function()
            select_textobject('@function.inner', to)
        end, { buf = buf, desc = 'TS: Function inner', })
        set({ 'x', 'o' }, 'ac', function()
            select_textobject('@class.outer', to)
        end, { buf = buf, desc = 'TS: Class outer', })
        set({ 'x', 'o' }, 'ic', function()
            select_textobject('@class.inner', to)
        end, { buf = buf, desc = 'TS: Class inner', })
        set({ 'x', 'o' }, 'aa', function()
            select_textobject('@parameter.outer', to)
        end, { buf = buf, desc = 'TS: Parameter outer', })
        set({ 'x', 'o' }, 'ia', function()
            select_textobject('@parameter.inner', to)
        end, { buf = buf, desc = 'TS: Parameter inner', })
        set({ 'x', 'o' }, 'as', function()
            select_textobject('@local.scope', 'locals')
        end, { buf = buf, desc = 'TS: Local scope', })

        set({ 'n', 'x', 'o' }, ']m', function()
            move.goto_next_start('@function.outer', to)
        end, { buf = buf, desc = 'TS: Function outer', })
        set({ 'n', 'x', 'o' }, ']]', function()
            move.goto_next_start('@class.outer', to)
        end, { buf = buf, desc = 'TS: Class outer', })
        set({ 'n', 'x', 'o' }, ']o', function()
            move.goto_next_start({ '@loop.inner', '@loop.outer' }, to)
        end, { buf = buf, desc = 'TS: Loop inner and outer', })
        set({ 'n', 'x', 'o' }, ']s', function()
            move.goto_next_start('@local.scope', 'locals')
        end, { buf = buf, desc = 'TS: Local scope', })
        set({ 'n', 'x', 'o' }, ']z', function()
            move.goto_next_start('@fold', 'folds')
        end, { buf = buf, desc = 'TS: Fold', })

        set({ 'n', 'x', 'o' }, ']M', function()
            move.goto_next_end('@function.outer', to)
        end, { buf = buf, desc = 'TS: Function outer', })
        set({ 'n', 'x', 'o' }, '][', function()
            move.goto_next_end('@class.outer', to)
        end, { buf = buf, desc = 'TS: Class outer', })

        set({ 'n', 'x', 'o' }, '[m', function()
            move.goto_previous_start('@function.outer', to)
        end, { buf = buf, desc = 'TS: Function outer', })
        set({ 'n', 'x', 'o' }, '[[', function()
            move.goto_previous_start('@class.outer', to)
        end, { buf = buf, desc = 'TS: Class outer', })

        set({ 'n', 'x', 'o' }, '[M', function()
            move.goto_previous_end('@function.outer', to)
        end, { buf = buf, desc = 'TS: Function outer', })
        set({ 'n', 'x', 'o' }, '[]', function()
            move.goto_previous_end('@class.outer', to)
        end, { buf = buf, desc = 'TS: Class outer', })

        -- Go to either the start or the end, whichever is closer.
        -- Use if you want more granular movements
        set({ 'n', 'x', 'o' }, ']f', function()
            move.goto_next('@conditional.outer', to)
        end, { buf = buf, desc = 'TS: Conditional outer', })
        set({ 'n', 'x', 'o' }, '[f', function()
            move.goto_previous('@conditional.outer', to)
        end, { buf = buf, desc = 'TS: Conditional outer', })
    end,
})
