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
