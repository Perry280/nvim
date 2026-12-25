if _G.user_is_root then return end

vim.opt.foldenable = false
vim.g.no_plugin_maps = true

local set = require('utils').keys.set
local nvim_ts = require('nvim-treesitter')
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

nvim_ts.install(parsers)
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
-- set({ 'n', 'x', 'o' }, ';', repeat_move.repeat_last_move_next, { desc = 'TS: Repeat the last move forward', })
-- set({ 'n', 'x', 'o' }, ',', repeat_move.repeat_last_move_previous, { desc = 'TS: Repeat the last move backward', })

-- vim way: ; goes to the direction you were moving.
set({ 'n', 'x', 'o' }, ';', repeat_move.repeat_last_move, {
    desc = 'TS: Repeat the last move in the same direction',
})
set({ 'n', 'x', 'o' }, ',', repeat_move.repeat_last_move_opposite, {
    desc = 'TS: Repeat the last move in the opposite direction',
})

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
        vim.bo.indentexpr = nvim_ts.indentexpr

        local buf = args.buf

        ---@format disable
        set({ 'x', 'o' }, 'af', function() select_textobject('@function.outer') end, { buf = buf, desc = 'TS: Select function outer', })
        set({ 'x', 'o' }, 'if', function() select_textobject('@function.inner') end, { buf = buf, desc = 'TS: Select function inner', })
        set({ 'n', 'x', 'o' }, ']f', function() move.goto_next_start('@function.outer') end, { buf = buf, desc = 'TS: Go to next function start', })
        set({ 'n', 'x', 'o' }, '[f', function() move.goto_previous_start('@function.outer') end, { buf = buf, desc = 'TS: Go to previous function start', })
        -- set({ 'n', 'x', 'o' }, ']F', function() move.goto_next_end('@function.outer') end, { buf = buf, desc = 'TS: Go to next function end', })
        -- set({ 'n', 'x', 'o' }, '[F', function() move.goto_previous_end('@function.outer') end, { buf = buf, desc = 'TS: Go to previous function end', })

        set({ 'x', 'o' }, 'ac', function() select_textobject('@class.outer') end, { buf = buf, desc = 'TS: Select class outer', })
        set({ 'x', 'o' }, 'ic', function() select_textobject('@class.inner') end, { buf = buf, desc = 'TS: Select class inner', })
        set({ 'n', 'x', 'o' }, ']c', function() move.goto_next_start('@class.outer') end, { buf = buf, desc = 'TS: Go to next class start', })
        set({ 'n', 'x', 'o' }, '[c', function() move.goto_previous_start('@class.outer') end, { buf = buf, desc = 'TS: Go to previous class start', })
        -- set({ 'n', 'x', 'o' }, ']C', function() move.goto_next_end('@class.outer') end, { buf = buf, desc = 'TS: Go to next class end', })
        -- set({ 'n', 'x', 'o' }, '[C', function() move.goto_previous_end('@class.outer') end, { buf = buf, desc = 'TS: Go to previous class end', })

        -- set({ 'x', 'o' }, 'aa', function() select_textobject('@parameter.outer') end, { buf = buf, desc = 'TS: Select parameter outer', })
        -- set({ 'x', 'o' }, 'ia', function() select_textobject('@parameter.inner') end, { buf = buf, desc = 'TS: Select parameter inner', })

        set({ 'x', 'o' }, 'as', function() select_textobject('@local.scope', 'locals') end, { buf = buf, desc = 'TS: Select local scope', })
        set({ 'n', 'x', 'o' }, ']s', function() move.goto_next_start('@local.scope', 'locals') end, { buf = buf, desc = 'TS: Go to next local scope', })
        set({ 'n', 'x', 'o' }, '[s', function() move.goto_previous_start('@local.scope', 'locals') end, { buf = buf, desc = 'TS: Go to previous local scope', })

        -- set({ 'n', 'x', 'o' }, ']o', function() move.goto_next_start({ '@loop.inner', '@loop.outer' }) end, { buf = buf, desc = 'TS: Go to next loop inner or outer', })
        -- set({ 'n', 'x', 'o' }, ']z', function() move.goto_next_start('@fold', 'folds') end, { buf = buf, desc = 'TS: Go to next fold', })

        -- set({ 'n', 'x', 'o' }, ']f', function() move.goto_next('@conditional.outer') end, { buf = buf, desc = 'TS: Go to next conditional outer', })
        -- set({ 'n', 'x', 'o' }, '[f', function() move.goto_previous('@conditional.outer') end, { buf = buf, desc = 'TS: Go to previous conditional outer', })
        ---@format enable
    end,
})
