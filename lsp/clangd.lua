---@param bufnr integer
---@param client vim.lsp.Client
local function switch_source_header(bufnr, client)
    local method_name = 'textDocument/switchSourceHeader'

    if not client or not client:supports_method(method_name --[[@as LspMethod]]) then
        vim.notify(
            ('[clangd] Method %s is not supported by any servers active on the current buffer'):format(method_name)
        )
        return
    end

    client:request(
        method_name --[[@as LspRequest]],
        vim.lsp.util.make_text_document_params(bufnr),
        function(err, result)
            if err then
                error(tostring(err))
            end

            if not result then
                vim.notify('[clangd] Corresponding file cannot be determined')
                return
            end

            vim.cmd.edit(vim.uri.to_fname(result))
        end,
        bufnr
    )
end

-- ---@param bufnr integer
-- ---@param client vim.lsp.Client
-- local function symbol_info(bufnr, client)
--     local method_name = 'textDocument/symbolInfo'

--     if not client or not client:supports_method(method_name --[[@as LspMethod]]) then
--         vim.notify('[clangd] Client not found', vim.log.levels.ERROR)
--         return
--     end

--     local win = vim.api.nvim_get_current_win()
--     client:request(
--         method_name --[[@as LspRequest]],
--         vim.lsp.util.make_position_params(win, client.offset_encoding),
--         ---@param res clangd.symbolInfo.SymbolDetails[]
--         function(err, res)
--             if err or #res == 0 then return end

--             local container = res[1].containerName
--             local container_row = container ~= vim.NIL and 'Container: ' .. container or nil
--             local name_row = 'Name: ' .. res[1].name

--             vim.lsp.util.open_floating_preview({ name_row, container_row, }, '', {
--                 height = container_row and 2 or 1,
--                 width = math.max(
--                     string.len(name_row),
--                     container_row and string.len(container_row) or 0
--                 ),
--                 focusable = false,
--                 focus = false,
--                 title = 'Symbol Info',
--             })
--         end,
--         bufnr
--     )
-- end

---@type vim.lsp.Config
return {
    cmd = { 'clangd' },
    filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
    root_markers = {
        '.clangd',
        '.clang-tidy',
        '.clang-format',
        'compile_commands.json',
        'compile_flags.txt',
        'configure.ac',
        '.git',
    },
    capabilities = {
        textDocument = {
            completion = {
                editsNearCursor = true,
            },
        },
        general = {
            positionEncodings = { 'utf-8', 'utf-16' },
        },
    },
    get_language_id = function(_, ftype)
        local t = {
            objc = 'objective-c',
            objcpp = 'objective-cpp',
            cuda = 'cuda-cpp',
        }
        return t[ftype] or ftype
    end,
    -- ---@type clangd.settings
    -- settings = {},

    on_init = function(client, init_result)
        if init_result.capabilities.positionEncoding then
            client.offset_encoding = init_result.capabilities.positionEncoding
        end
    end,
    on_attach = function(client, bufnr)
        local set = require('utils').keys.set

        vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdSwitchSourceHeader', function()
            switch_source_header(bufnr, client)
        end, { desc = 'clangd: Switch between source/header' })

        set('n', 'grh', function()
            switch_source_header(bufnr, client)
        end, { buf = bufnr, desc = 'clangd: Switch between source/header', })

        -- vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdShowSymbolInfo', function()
        --     symbol_info(bufnr, client)
        -- end, { desc = 'clangd: Show symbol info' })

        -- set('n', 'grs', function()
        --     symbol_info(bufnr, client)
        -- end, { buf = bufnr, desc = 'clangd: Show symbol info' })
    end,
}
