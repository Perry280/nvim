---@param bufnr integer
---@param client vim.lsp.Client
local function switch_source_header(bufnr, client)
    local method_name = 'textDocument/switchSourceHeader'

    if not client or not client:supports_method(method_name --[[@as LspMethod]]) then
        vim.notify(
            ('[clangd] Method %s is not supported by any servers active on the current buffer')
            :format(method_name)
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

    -- ---@type clangd.settings
    -- settings = {},
    -- ---@type clangd.init_options
    -- init_options = {},

    get_language_id = function(_, ftype)
        local t = {
            objc = 'objective-c',
            objcpp = 'objective-cpp',
            cuda = 'cuda-cpp',
        }
        return t[ftype] or ftype
    end,
    on_init = function(client, init_result)
        if init_result.capabilities.positionEncoding then
            client.offset_encoding = init_result.capabilities.positionEncoding
        end
    end,
    on_attach = function(client, bufnr)
        vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdSwitchSourceHeader', function()
            switch_source_header(bufnr, client)
        end, { desc = 'clangd: Switch between source/header' })

        require('utils').keys.set('n', 'grh', function()
            switch_source_header(bufnr, client)
        end, { buf = bufnr, desc = 'clangd: Switch between source/header', })
    end,
}
