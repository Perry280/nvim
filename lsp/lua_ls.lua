---@type vim.lsp.Config
return {
    cmd = { 'lua-language-server', },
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
        { '.git', },
    },
    ---@type lua_ls.settings
    settings = {
        Lua = {
            codeLens = { enable = true, },
            completion = {
                callSnippet = 'Both',
                keywordSnippet = 'Both',
            },
            diagnostics = {
                severity = {
                    ['codestyle-check'] = 'Information!',
                    ['duplicate-index'] = 'Error!',
                    ['duplicate-set-field'] = 'Error!',
                    invisible = 'Error!',
                    ['missing-fields'] = 'Error!',
                    ['missing-parameter'] = 'Error!',
                    ['missing-return'] = 'Error!',
                    ['missing-return-value'] = 'Error!',
                    ['name-style-check'] = 'Information!',
                    ['param-type-mismatch'] = 'Error!',
                    ['redundant-parameter'] = 'Error!',
                    ['redundant-return-value'] = 'Error!',
                    ['return-type-mismatch'] = 'Error!',
                    ['undefined-doc-param'] = 'Error!',
                },
            },
            format = {
                enable = true,
                defaultConfig = {
                    align_function_params = 'false',
                    align_if_branch = 'true',
                    break_all_list_when_line_exceed = 'true',
                    end_statement_with_semicolon = 'same_line',
                    insert_final_newline = 'false',
                    max_line_length = '100',
                },
            },
            hint = {
                enable = true,
                semicolon = 'Disable',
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
                        'lua/?/init.lua',
                    },
                },
                diagnostics = { globals = { 'vim', }, },
                workspace = {
                    checkThirdParty = 'Disable',
                    library = {
                        vim.env.VIMRUNTIME,
                        '${3rd}/luv/library',
                        -- '${3rd}/busted/library',
                        -- vim.fn.stdpath('config'),
                        -- '~/.local/share/nvim/site/pack/core'
                    },
                    -- library = vim.api.nvim_get_runtime_file('', true),
                },
            } --[[@as _.lua_ls.settings.Lua]]
        )
    end,
}
