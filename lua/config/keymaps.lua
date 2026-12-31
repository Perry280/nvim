local set = require('utils').keys.set

set('n', '<leader>R', vim.cmd.restart, { desc = 'Restart' })

set('n', '<leader>s', vim.cmd.wall, { desc = 'Save' })
set('n', '<leader>q', vim.cmd.xall, { desc = 'Save and quit' })
set('n', '<leader>bd', vim.cmd.bdelete, { desc = 'Delete current buffer from the buffer list' })
set('n', '<leader>bw', vim.cmd.bwipeout, { desc = 'Completely delete current buffer' })
set('n', '<Esc>', vim.cmd.nohlsearch, { desc = 'Turn off search highlight' })
-- set('n', '<F2>', vim.cmd.checkhealth, { desc = 'Open checkhealth' })

set('n', 'n', 'nzzzv', { desc = 'Next pattern searched and center' })
set('n', 'N', 'Nzzzv', { desc = 'Previous pattern searched and center' })
set('n', '<C-u>', '<C-u>zz', { desc = 'Page up and center' })
set('n', '<C-d>', '<C-d>zz', { desc = 'Page down and center' })

set('x', '<', '<gv', { desc = 'Remove a level of indentation to selected lines' })
set('x', '>', '>gv', { desc = 'Add a level of indentation from selected lines' })
set('x', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selected lines down' })
set('x', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selected lines up' })

set('n', '<M-h>', '<C-W>h', { desc = 'Jump to window to the left' })
set('n', '<M-j>', '<C-W>j', { desc = 'Jump to window below' })
set('n', '<M-k>', '<C-W>k', { desc = 'Jump to window above' })
set('n', '<M-l>', '<C-W>l', { desc = 'Jump to window to the right' })

set('t', '<M-h>', '<C-\\><C-N><C-W>h', { desc = 'Jump to buffer to the left' })
set('t', '<M-k>', '<C-\\><C-N><C-W>k', { desc = 'Jump to buffer above' })
set('t', '<M-l>', '<C-\\><C-N><C-W>l', { desc = 'Jump to buffer to the' })
set('t', '<M-j>', '<C-\\><C-N><C-W>j', { desc = 'Jump to buffer below' })

set('n', '<C-Up>', '<Cmd>resize +2<CR>', { desc = 'Increase height of the current window' })
set('n', '<C-Down>', '<Cmd>resize -2<CR>', { desc = 'Decrease height of the current window' })
set('n', '<C-Right>', '<Cmd>vertical resize +2<CR>', {
    desc = 'Increase width of the current window',
})
set('n', '<C-Left>', '<Cmd>vertical resize -2<CR>', { desc = 'Decrease width of the current window' })

set({ 'i', 'c' }, '<M-h>', '<Left>', { desc = 'Same as <Left>' })
set({ 'i', 'c' }, '<M-j>', '<Down>', { desc = 'Same as <Down>' })
set({ 'i', 'c' }, '<M-k>', '<Up>', { desc = 'Same as <Up>' })
set({ 'i', 'c' }, '<M-l>', '<Right>', { desc = 'Same as <Right>' })
set({ 'i', 'c' }, '<M-e>', '<End>', { desc = 'Same as <End>' })
set('i', '<M-w>', '<C-o>w', { desc = 'Jump to next word' })
set('i', '<M-b>', '<C-o>b', { desc = 'Jump to previous word' })
set('i', '<M-0>', '<C-o>0', { desc = 'Same as <Home>' })
set('i', '<M-i>', '<C-o>_', { desc = 'Jump to start of the line' })
set('c', '<M-w>', '<S-Right>', { desc = 'Jump to next word' })
set('c', '<M-b>', '<S-Left>', { desc = 'Jump to previous word' })

set({ 'n', 'x' }, '<leader>m', function()
    local arg = nil
    if vim.api.nvim_get_mode().mode == 'n' then
        arg = vim.fn.expand('<cword>')
    else
        local region = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), {
            type = 'v',
            exclusive = false,
        })
        arg = #region == 1 and region[1] or region
    end

    if type(arg) ~= 'string' or not pcall(vim.cmd.Man, arg) then
        local on_new_line = false
        if type(arg) == 'table' then
            arg = table.concat(arg, '\n')
            on_new_line = true
        elseif arg:len() >= 15 then
            on_new_line = true
        end

        vim.notify(
            (on_new_line
                and 'man: No available entry for:\n\n%s'
                or 'man: No available entry for: "%s"'
            ):format(arg),
            vim.log.levels.ERROR
        )
    end
end, { desc = 'Open man page of the word under cursor or selected' })

set('n', '<F9>', vim.cmd.make, { desc = 'Run make' })
set('n', '<F10>', function() vim.cmd.make('clean') end, { desc = 'Run make' })

-- Terminal
set('t', '<C-q>', '<C-\\><C-N>', { desc = 'Switch to normal mode' })

if _G.user_is_root then
    -- Terminal
    set('n', '<leader>tt', '<Cmd>tabnew<CR><Cmd>terminal<CR>i', {
        desc = 'Open terminal in a new tab',
    })

    local open_term = require('utils').terminal.open_term
    set('n', '<leader>th', function()
        open_term('horizontal')
    end, { desc = 'Open terminal in a new horizontal buffer', })

    set('n', '<leader>tv', function()
        open_term('vertical')
    end, { desc = 'Open terminal in a new vertical buffer', })

    set('n', '<leader>tf', function()
        open_term('floating')
    end, { desc = 'Open terminal in a new floating window', })
end

if not _G.user_is_root then
    set('n', '<leader>P', function()
        vim.pack.update(nil, { offline = true })
    end, { desc = 'View installed packages' })

    set('n', '<leader>U', vim.pack.update, { desc = 'Update installed packages' })

    vim.api.nvim_create_autocmd('FileType', {
        pattern = 'nvim-pack',
        callback = function(args)
            local bufnr = args.buf
            set('n', 'Q', vim.cmd.quit, { buf = bufnr, })
            set('n', 'U', vim.cmd.write, { buf = bufnr, })
        end
    })
end
