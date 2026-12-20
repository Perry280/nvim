if _G.user_is_root then return end

---@diagnostic disable: undefined-global

---@alias Snacks
---| 'animate'
---| 'bigfile'
---| 'bufdelete'
---| 'dashboard'
---| 'debug'
---| 'dim'
---| 'explorer'
---| 'gh'
---| 'git'
---| 'gitbrowse'
---| 'image'
---| 'indent'
---| 'input'
---| 'keymap'
---| 'layout'
---| 'lazygit'
---| 'notifier'
---| 'notify'
---| 'picker'
---| 'profiler'
---| 'quickfile'
---| 'rename'
---| 'scope'
---| 'scratch'
---| 'scroll'
---| 'statuscolumn'
---| 'terminal'
---| 'toggle'
---| 'util'
---| 'win'
---| 'words'
---| 'zen'

---@type table<Snacks, table>
local opts = {
    explorer = {
        enabled = true,
        replace_netrw = true,
        trash = false,
    },
    indent = { -- │
        enabled = true,
        animate = { enabled = false, },
        -- scope = { underline = true, }
    },
    picker = { enabled = true, },
    quickfile = {
        enabled = true,
        exclude = {},
    },
    rename = { enabled = true, },
    scope = {
        enabled = true,
        treesitter = { blocks = { enabled = true, }, },
        keys = {
            textobject = {
                ii = { treesitter = { blocks = { enabled = true } }, },
                ai = { treesitter = { blocks = { enabled = true } }, },
            },
            jump = { ['[i'] = nil, [']i'] = nil, },
        },
    },
    terminal = { enabled = true, },
}

require('snacks').setup(opts)
local set = require('utils').keys.set

if opts.explorer.enabled then
    vim.g.loaded_nvim_dir_plugin = 1
    vim.g.loaded_netrw           = 1


    local SE = Snacks.explorer
    local snacks_explorer_opts = {
        win = {
            list = {
                keys = {
                    ['o'] = false,
                    --[[['<C-t>'] = false,]]
                },
            },
        },
    }

    set('n', '<leader>fe', function() SE.open(snacks_explorer_opts) end,
        {
            desc = 'Snacks: explorer',
        })
end

if opts.picker.enabled then
    local SP = Snacks.picker
    local vertical_win = {
        layout = {
            preset = 'right',
            layout = { width = 1 / 4, },
        },
    }
    local horizontal_win = {
        layout = {
            preset = 'bottom',
            layout = { width = 1 / 3, },
        },
    }
    local floating_win = { win = { input = { keys = nil, }, }, }

    set('n', '<leader>ff', function()
        SP.smart({ multi = { "files", }, })
    end, { desc = 'Snacks: Find files', })

    set('n', '<leader>fg', SP.grep, { desc = 'Snacks: Grep', })
    set('n', '<leader>fb', SP.buffers, { desc = 'Snacks: Buffers', })

    set('n', '<leader>fs', function() SP.lsp_symbols(vertical_win) end, { desc = 'Snacks: Symbols', })
    set('n', '<leader>fr', function()
        SP.lsp_references(horizontal_win)
    end, { desc = 'Snacks: References', })

    set('n', '<leader>fd', function()
        SP.diagnostics_buffer(horizontal_win)
    end, { desc = 'Snacks: Diagnostics in buffer', })

    set('n', '<leader>fD', function()
        SP.diagnostics(horizontal_win)
    end, { desc = 'Snacks: Diagnostics in workspace', })

    set('n', '<leader>fG', function()
        SP.git_status(floating_win)
    end, { desc = 'Snacks: Git status', })
end

if opts.terminal.enabled then
    local size = require('utils').windows.fallback_window_size
    local horizontal_term_opts = {
        win = {
            height = size,
        },
        start_insert = true,
        auto_insert = false,
        auto_close = true,
        interactive = false,
    }
    local vertical_term_opts = {
        win = {
            width = size,
            position = 'right',
        },
        start_insert = true,
        auto_insert = false,
        auto_close = true,
        interactive = false,
    }
    local ST_open = Snacks.terminal.open

    set('n', '<leader>th', function()
        ST_open(nil, horizontal_term_opts)
    end, { desc = 'Snacks: Horizonal terminal', })

    set('n', '<leader>tv', function()
        ST_open(nil, vertical_term_opts)
    end, { desc = 'Snacks: Vertical terminal', })
end
