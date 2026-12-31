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

---@class SnacksOpts
---@field enabled boolean

---@class (exact) SnacksSpecs
---@field opts SnacksOpts
---@field config? function

local set = require('utils').keys.set

---@type table<Snacks, SnacksSpecs>
local plugins = {
    explorer = {
        opts = {
            enabled = true,
            replace_netrw = true,
            trash = false,
        },
        config = function()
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

            set('n', '<leader>fe', function()
                SE.open(snacks_explorer_opts)
            end, { desc = 'Snacks: explorer', })
        end,
    },
    indent = {
        opts = { -- │
            enabled = true,
            animate = { enabled = false, },
            -- scope = { underline = true, }
        },
    },
    picker = {
        opts = {
            enabled = true,
            sources = {
                man = {
                    transform = function(item)
                        item.text = item.ref
                        return item
                    end,
                    matcher = { sort_empty = true },
                    sort = { fields = { 'score:desc', 'page', 'section', 'idx', }, },
                },
            },
        },
        config = function()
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

            set('n', '<leader>ff', function()
                SP.smart({ multi = { "files", }, })
            end, { desc = 'Snacks: Find files', })

            set('n', '<leader>fg', SP.grep, { desc = 'Snacks: Grep', })
            set('n', '<leader>fb', SP.buffers, { desc = 'Snacks: Buffers', })

            set('n', '<leader>fs', function() SP.lsp_symbols(vertical_win) end,
                { desc = 'Snacks: Symbols', })
            set('n', '<leader>fr', function()
                SP.lsp_references(horizontal_win)
            end, { desc = 'Snacks: References', })

            set('n', '<leader>fd', function()
                SP.diagnostics_buffer(horizontal_win)
            end, { desc = 'Snacks: Diagnostics in buffer', })

            set('n', '<leader>fD', function()
                SP.diagnostics(horizontal_win)
            end, { desc = 'Snacks: Diagnostics in workspace', })

            set('n', '<leader>fG', SP.git_status, { desc = 'Snacks: Git status', })
            set('n', '<leader>fm', SP.man, { desc = 'Snacks: Man pages', })
        end,
    },
    quickfile = {
        opts = {
            enabled = true,
            exclude = {},
        },
    },
    scope = {
        opts = {
            enabled = false,
            treesitter = { blocks = { enabled = true, }, },
            keys = {
                textobject = {
                    ii = { treesitter = { blocks = { enabled = true } }, },
                    ai = { treesitter = { blocks = { enabled = true } }, },
                },
                jump = { ['[i'] = nil, [']i'] = nil, },
            },
        },
    },
    terminal = {
        opts = { enabled = true },
        config = function()
            local size = require('utils').windows.fallback_window_size
            local term_opts = {
                auto_close = true,
                auto_insert = false,
                interactive = false,
                start_insert = true,
            }
            local horizontal_win_opts = {
                win = {
                    height = size,
                },
            }
            local vertical_term_opts = {
                win = {
                    width = size,
                    position = 'right',
                },
            }
            local ST_open = Snacks.terminal.open

            set('n', '<leader>th', function()
                ST_open(nil, vim.tbl_deep_extend('force', term_opts, horizontal_win_opts))
            end, { desc = 'Snacks: Horizonal terminal', })

            set('n', '<leader>tv', function()
                ST_open(nil, vim.tbl_deep_extend('force', term_opts, vertical_term_opts))
            end, { desc = 'Snacks: Vertical terminal', })
        end
    },
}

require('snacks').setup(vim.iter(plugins):fold(
    {},
    ---@param acc table<Snacks, SnacksOpts>
    ---@param k Snacks
    ---@param v SnacksSpecs
    function(acc, k, v)
        acc[k] = v.opts
        return acc
    end
))

for _, plugin_specs in pairs(plugins) do
    if plugin_specs.opts.enabled and plugin_specs.config then
        plugin_specs.config()
    end
end
