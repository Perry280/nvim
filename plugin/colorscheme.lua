if _G.user_is_root or not _G.is_terminal_emulator then return end

---@class (exact) Colorscheme
---@field [1] string
---@field name? string
---@field opts? table

---@type Colorscheme[]
local colorschemes = {
    {
        'rose-pine/neovim',
        name = 'rose-pine',
        opts = {
            -- dim_inactive_windows = true,
            extend_background_behind_borders = true,
            enable = { legacy_highlights = false, },
            styles = { transparency = false, },
            highlight_groups = {
                CurSearch = { fg = 'base', bg = 'leaf', inherit = false },
                Search = { fg = 'text', bg = 'leaf', blend = 20, inherit = false },
            },
        },
    },
    -- {
    --     'catppuccin/nvim',
    --     name = 'catppuccin',
    --     opts = {
    --         -- transparent_background = true,
    --         -- float = {
    --         --     transparent = true,
    --         -- },
    --         term_colors = true,
    --         default_integrations = false,
    --         integrations = {
    --             blink = {
    --                 style = 'solid',
    --             },
    --             lualine = {
    --                 all = function(colors)
    --                     return {
    --                         normal = {
    --                             a = { bg = colors.lavender, gui = 'italic' },
    --                             b = { fg = colors.lavender },
    --                         }
    --                     }
    --                 end,
    --                 macchiato = { normal = { a = { bg = '#abcdef' }, }, },
    --             },
    --             harpoon = true,
    --             mini = {
    --                 enabled = true,
    --                 indentscope_color = '',
    --             },
    --             snacks = {
    --                 enabled = true,
    --                 indent_scope_color = '',
    --             },
    --             telescope = {
    --                 enabled = true,
    --             },
    --             lsp_trouble = true,
    --             neotree = true,
    --         },
    --         highlight = {
    --             enable = true,
    --             additional_vim_regex_highlighting = false
    --         },
    --     }
    -- },
    -- {
    --     'alexvzyl/nordic.nvim',
    --     name = 'nordic',
    --     opts = {
    --         transparent = {
    --             bg = true,
    --             float = false,
    --         }
    --     }
    -- },
    -- {
    --     'folke/tokyonight.nvim',
    --     name = 'tokyonight',
    -- },
    -- {
    --     'cocopon/iceberg.vim',
    --     name = 'iceberg',
    -- },
    -- {
    --     'shaunsingh/nord.nvim',
    --     name = 'nord',
    -- },
    -- {
    --     'darkvoid-theme/darkvoid.nvim',
    --     name = 'darkvoid',
    -- },
    -- {
    --     'rebelot/kanagawa.nvim',
    --     name = 'kanagawa',
    -- },
    -- {
    --     'vague-theme/vague.nvim',
    --     name = 'vague',
    -- },
    -- {
    --     'olivercederborg/poimandres.nvim',
    --     name = 'poimandres',
    -- },
    -- {
    --     'slugbyte/lackluster.nvim',
    --     name = 'lackluster',
    -- },
}

vim.opt.background = 'dark'

for _, colorscheme in ipairs(colorschemes) do
    if colorscheme.opts then
        require(colorscheme.name).setup(colorscheme.opts)
    end
end

vim.cmd.colorscheme('rose-pine')
