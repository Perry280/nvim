local ui2 = require('vim._core.ui2')
vim.o.messagesopt = "hit-enter,history:500,maxheight:50,pager:<CR>,progress:c,timeout:5000"

ui2.enable({
    enable = true,
    msg = {
        targets = {
            [''] = 'cmd',
            bufwrite = 'cmd',
            completion = 'cmd',
            confirm = 'cmd',
            echo = 'msg',
            echoerr = 'pager',
            echomsg = 'cmd',
            empty = 'cmd',
            emsg = 'pager',
            list_cmd = 'pager',
            lua_error = 'pager',
            lua_print = 'msg',
            progress = 'pager',
            quickfix = 'msg',
            rpc_error = 'pager',
            search_cmd = 'cmd',
            search_count = 'cmd',
            shell_cmd = 'pager',
            shell_err = 'pager',
            shell_out = 'pager',
            shell_ret = 'msg',
            undo = 'cmd',
            verbose = 'pager',
            wildlist = 'cmd',
            wmsg = 'msg',
        },
        dialog = {
            height = 0.5,
        },
        msg = {
            height = 0.3,
        },
        pager = {
            height = 0.5,
        },
    },
})

vim.api.nvim_create_autocmd('FileType', {
    pattern = 'msg',
    callback = function()
        local win = ui2.wins and ui2.wins.msg
        if win and vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_set_option_value(
                'winhighlight',
                'Normal:NormalFloat,FloatBorder:FloatBorder',
                { scope = 'local', win = win }
            )
        end
    end,
})

local msgs = require('vim._core.ui2.messages')
local orig_set_pos = msgs.set_pos
msgs.set_pos = function(tgt, focus)
    orig_set_pos(tgt, focus)
    if (tgt == 'msg' or tgt == nil) and vim.api.nvim_win_is_valid(ui2.wins.msg) then
        pcall(vim.api.nvim_win_set_config, ui2.wins.msg, {
            relative = 'editor',
            anchor = 'NE',
            row = 1,
            col = vim.o.columns - 1,
            border = 'rounded',
        } --[[@as vim.api.keyset.win_config]])
    end
end
