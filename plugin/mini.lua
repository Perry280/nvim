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
    -- comment = { options = { ignore_blank_line = true, }, },
    cursorword = true,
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
    surround = {
        respect_selection_type = true,
        search_method = 'cover_or_next',
    },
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

    local function short_path(path, cwd)
        cwd = cwd or vim.fn.getcwd()
        -- Ensure `cwd` is treated as directory path (to not match similar prefix)
        cwd = cwd:sub(-1) == '/' and cwd or (cwd .. '/')
        if vim.startswith(path, cwd) then return path:sub(cwd:len() + 1) end
        local res = vim.fn.fnamemodify(path, ':~')
        if _G.on_windows then res = res:gsub('\\', '/') end
        return res
    end

    local function remove_selected_path(cwd, opts)
        local paths = MiniVisits.list_paths(cwd, opts)
        local cwd_to_short = cwd == '' and vim.fn.getcwd() or cwd
        local items = vim.tbl_map(function(path)
            return {
                path = path,
                text = short_path(path, cwd_to_short)
            }
        end, paths)
        local select_opts = {
            prompt = 'Remove a path',
            format_item = function(item) return item.text end
        }
        local on_choice = function(item)
            if item == nil then return end
            MiniVisits.remove_label(label, item.path)
        end

        vim.ui.select(items, select_opts, on_choice)
    end

    set('n', '<leader>vR', function()
        remove_selected_path(nil, { filter = label, })
    end, { desc = 'MiniVisits: Remove label from selected buffer buffers', })
end

if active_plugins.icons then
    MiniIcons.mock_nvim_web_devicons()
end
