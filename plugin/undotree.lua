vim.cmd.packadd('nvim.undotree')

require('utils').keys.set('n', '<leader><F5>', function()
    require('undotree').open({ command = require('utils').windows.width(0.2) .. 'vnew' })
end, { desc = 'Undotree' })
