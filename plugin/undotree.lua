vim.cmd.packadd('nvim.undotree')

local undotree_open = require('undotree').open
local command = require('utils').windows.width(0.2) .. 'vnew'

require('utils').keys.set('n', '<leader><F5>', function()
    undotree_open({ command = command })
end, { desc = 'Undotree' })
