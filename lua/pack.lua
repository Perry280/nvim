-- ---@param which 'all' | 'active' | 'inactive'
-- ---@return string[]
-- local function get_plugins(which)
--     local pkg_iter = vim.iter(vim.pack.get())

--     if which ~= 'all' then
--         local active_pkg_requested = which == 'active'

--         ---@param x vim.pack.PlugData
--         pkg_iter = pkg_iter:filter(function(x)
--             return x.active == active_pkg_requested
--         end)
--     end

--     ---@param x vim.pack.PlugData
--     ---@diagnostic disable-next-line: missing-return-value
--     return pkg_iter:map(function(x) return x.spec.name end):totable()
-- end


-- vim.api.nvim_create_user_command('PackGet', function(args)
--     vim.print(vim.pack.get(args.fargs))
-- end, { nargs = '+', })

-- vim.api.nvim_create_user_command('PackGetAll', function()
--     local pkg_names = get_plugins('all')
--     if #pkg_names == 0 then
--         vim.notify('No plugins found.')
--     else
--         vim.print(pkg_names)
--     end
-- end, {})

-- vim.api.nvim_create_user_command('PackGetInactive', function()
--     local pkg_names = get_plugins('inactive')
--     if #pkg_names == 0 then
--         vim.notify('No inactive plugins found.')
--     else
--         vim.print(pkg_names)
--     end
-- end, {})

-- vim.api.nvim_create_user_command('PackGetActive', function()
--     local pkg_names = get_plugins('active')
--     if #pkg_names == 0 then
--         vim.notify('No active plugins found.')
--     else
--         vim.print(pkg_names)
--     end
-- end, {})

local on_update = {
    ['nvim-treesitter'] = vim.cmd.TSUpdate,
    ['blink.cmp'] = function() require('blink.cmp').build():pwait() end,
}

vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        local name = ev.data.spec.name
        local kind = ev.data.kind
        local active = ev.data.active
        if on_update[name] and kind == 'update' then
            if not active then vim.cmd.packadd(name) end
            on_update[name]()
        end
    end
})

local function gh(plugin) return 'https://github.com/' .. plugin end
-- local function cb(plugin) return 'https://codeberg.org/' .. plugin end

vim.pack.add({
    -- { src = cb 'evergarden/nvim.git',                         name = 'evergarden' },
    -- { src = gh 'AlexvZyl/nordic.nvim',                        name = 'nordic', },
    -- { src = gh 'EdenEast/nightfox.nvim',                      name = 'nightfox', },
    -- { src = gh 'Everblush/nvim',                              name = 'everblush' },
    -- { src = gh 'catppuccin/nvim',                             name = 'catppuccin', },
    -- { src = gh 'folke/tokyonight.nvim',                       name = 'tokyonight', },
    -- { src = gh 'gbprod/nord.nvim',                            name = 'nord', },
    -- { src = gh 'rebelot/kanagawa.nvim',                       name = 'kanagawa', },
    { src = gh 'rose-pine/neovim',                            name = 'rose-pine', },
    -- { src = gh 'sainnhe/everforest', },
    -- { src = gh 'thesimonho/kanagawa-paper.nvim',              name = 'kanagawa-paper', },
    -- { src = gh 'tiagovla/tokyodark.nvim',                     name = 'tokyodark', },
    -- { src = gh '',                                            name = '', },

    { src = gh 'folke/snacks.nvim',                           name = 'snacks', },
    { src = gh 'nvim-lualine/lualine.nvim',                   name = 'lualine', },
    { src = gh 'nvim-mini/mini.nvim',                         name = 'mini', },
    { src = gh 'nvim-treesitter/nvim-treesitter', },
    { src = gh 'nvim-treesitter/nvim-treesitter-textobjects', },
    { src = gh 'saghen/blink.cmp', },
    { src = gh 'saghen/blink.lib', },
})
