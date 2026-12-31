if _G.user_is_root then return end
vim.o.autocomplete = false


local cmp = require('blink.cmp')

cmp.build():pwait()
cmp.setup({
    cmdline = {
        keymap = {
            ['<Tab>'] = { 'show', 'accept' },
            ['<Left>'] = false,
            ['<Right>'] = false,
        },
        completion = {
            menu = { auto_show = true },
            ghost_text = { enabled = false, },
        },
    },
    completion = {
        keyword = { range = 'full' },
        menu = {
            draw = {
                treesitter = { 'lsp', },
                columns = {
                    { 'label',     'label_description', gap = 1 },
                    { 'kind_icon', gap = 1,             'kind' }
                },
            },
        },
        trigger = {
            show_on_backspace = true,
            show_on_backspace_in_keyword = true,
        },
        documentation = { auto_show = true },
    },
    fuzzy = {
        sorts = {
            'exact',
            'score',
            'sort_text',
        },
    },
    keymap = {
        preset = 'default',
        ['<C-u>'] = { 'scroll_signature_up', 'fallback' },
        ['<C-d>'] = { 'scroll_signature_down', 'fallback' },
    },
    signature = { enabled = true },
    sources = {
        default = {
            'lsp',
            'path',
            'snippets',
            'buffer',
            -- 'omni',
            -- 'cmdline',
        },
    },
})

vim.lsp.config('*', {
    -- capabilities = vim.tbl_deep_extend('force',
    --     vim.lsp.protocol.make_client_capabilities(),
    --     blink.get_lsp_capabilities({}, false)
    -- ),
    capabilities = cmp.get_lsp_capabilities(),
})
