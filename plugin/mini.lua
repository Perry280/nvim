if _G.user_is_root then return end

---@diagnostic disable: undefined-global

---@alias MiniPlugins
---| 'ai'
---| 'align'
---| 'animate'
---| 'base16'
---| 'basics'
---| 'bracketed'
---| 'bufremove'
---| 'clue'
---| 'cmdline'
---| 'colors'
---| 'comment'
---| 'completion'
---| 'cursorword'
---| 'deps'
---| 'diff'
---| 'doc'
---| 'extra'
---| 'files'
---| 'fuzzy'
---| 'git'
---| 'hipatterns'
---| 'hues'
---| 'icons'
---| 'indentscope'
---| 'input'
---| 'jump'
---| 'jump2d'
---| 'keymap'
---| 'map'
---| 'misc'
---| 'move'
---| 'notify'
---| 'operators'
---| 'pairs'
---| 'pick'
---| 'sessions'
---| 'snippets'
---| 'splitjoin'
---| 'starter'
---| 'statuscolumn'
---| 'statusline'
---| 'surround'
---| 'tabline'
---| 'test'
---| 'trailspace'
---| 'visits'

---@type table<MiniPlugins, boolean | table>
local active_plugins = {
    comment = { options = { ignore_blank_line = true, }, },
    cursorword = { delay = 80, },
    diff = { -- │
        view = {
            style = 'sign',
            signs = { add = '│', change = '│', delete = '│' },
        },
    },
    icons = true,
    pairs = {
        mappings = {
            ['('] = { action = 'open', pair = '()', neigh_pattern = '^[^\\][^%w%)]$' },
            ['['] = { action = 'open', pair = '[]', neigh_pattern = '^[^\\][^%w%]]$' },
            ['{'] = { action = 'open', pair = '{}', neigh_pattern = '^[^\\][^%w}]$' },

            [')'] = { action = 'close', pair = '()', neigh_pattern = '^[^\\]' },
            [']'] = { action = 'close', pair = '[]', neigh_pattern = '^[^\\]' },
            ['}'] = { action = 'close', pair = '{}', neigh_pattern = '^[^\\]' },

            ['"'] = {
                action = 'closeopen',
                pair = '""',
                neigh_pattern = '^[^\\][^%w"]$',
                register = { cr = false }
            },
            ["'"] = {
                action = 'closeopen',
                pair = "''",
                neigh_pattern = "^[^\\][^%w']$",
                register = { cr = false }
            },
            ['`'] = {
                action = 'closeopen',
                pair = '``',
                neigh_pattern = '^[^\\][^%w`]$',
                register = { cr = false }
            },
        },
    },
    surround = { respect_selection_type = true, },
    visits = true,
}

for plugin, opts in pairs(active_plugins) do
    if opts then
        require('mini.' .. plugin).setup(type(opts) == 'table' and opts or nil)
    end
end

local set = require('utils').keys.set

if active_plugins.visits then
    local label = 'core'
    set('n', '<leader>va', function()
        MiniVisits.add_label(label)
    end, { desc = 'MiniVisits: Add label to current buffer', })

    set('n', '<leader>vr', function()
        MiniVisits.remove_label(label)
    end, { desc = 'MiniVisits: Remove label from current buffer', })

    set('n', '<leader>vc', function()
        MiniVisits.remove_path("")
    end, { desc = 'MiniVisits: Clear lables from all buffers', })

    set('n', '<leader>vp', function()
        MiniVisits.select_path(nil, { filter = label, }) -- snacks_picker_input
    end, { desc = 'MiniVisits: Labeled buffers', })

    set('n', '<C-n>', function()
        MiniVisits.iterate_paths('forward', nil, { filter = label, wrap = true, })
    end, { desc = 'MiniVisits: Next labeled buffer', })

    set('n', '<C-p>', function()
        MiniVisits.iterate_paths('backward', nil, { filter = label, wrap = true, })
    end, { desc = 'MiniVisits: Previous labeled buffer', })
end

if active_plugins.icons then
    MiniIcons.mock_nvim_web_devicons()
end
