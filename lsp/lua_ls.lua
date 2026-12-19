---@type vim.lsp.Config
return {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua', },
    root_markers = {
        {
            '.emmyrc.json',
            '.luarc.json',
            '.luarc.jsonc',
        },
        {
            '.luacheckrc',
            '.stylua.toml',
            'stylua.toml',
            'selene.toml',
            'selene.yml',
        },
        { '.git' },
    },
    ---@type lua_ls.settings
    settings = {
        Lua = {
            addonManager = { enable = false, },
            codeLens = { enable = true },
            completion = {
                callSnippet = 'Both',
                keywordSnippet = 'Both',
            },
            -- diagnostics = {
            --     neededFileStatus = {
            --         ['codestyle-check'] = 'Any',
            --     },
            -- },
            hint = {
                enable = true,
                semicolon = 'Disable',
            },
            format = {
                enable = true,
                defaultConfig = {
                    align_function_params = 'false',
                    call_arg_parentheses = 'always',
                    max_line_length = '100',
                    space_around_table_field_list = 'true',
                    trailing_table_separator = 'always',
                }
            },
            type = {
                checkTableShape = true,
            },
        },
    },
    on_init = function(client, _)
        if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath('config') and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
                return
            end
        end

        client.config.settings.Lua = vim.tbl_deep_extend('force',
            client.config.settings.Lua --[[@as _.lua_ls.settings.Lua]],
            {
                runtime = {
                    version = 'LuaJIT',
                    path = {
                        'lua/?.lua',
                        'lua/?/init.lua'
                    },
                },
                diagnostics = { globals = { 'vim', }, },
                workspace = {
                    checkThirdParty = false,
                    library = {
                        vim.env.VIMRUNTIME,
                        '${3rd}/luv/library',
                        -- '${3rd}/busted/library',
                        -- vim.fn.stdpath('config'),
                        -- '~/.local/share/nvim/site/pack/core'
                    }
                    -- library = vim.api.nvim_get_runtime_file('', true),
                },
            } --[[@as _.lua_ls.settings.Lua]]
        )
    end,
}
