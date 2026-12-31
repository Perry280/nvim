local api = vim.api
local augroup = api.nvim_create_augroup('DiagnosticFloatingWindow', { clear = true })

vim.diagnostic.config({
    signs = {
        text = _G.is_terminal_emulator and {
            ERROR = '󰅚',
            WARN  = '󰀪',
            INFO  = '󰋽',
            HINT  = '󰌶',
        } or nil,
        numhl = {
            ERROR = 'DiagnosticError',
            WARN  = 'DiagnosticWarn',
            INFO  = 'DiagnosticInfo',
            HINT  = 'DiagnosticHint',
        },
    },
    severity_sort = true,
    update_in_insert = false,
})

local diagnostic_enabled = true
vim.diagnostic.enable(diagnostic_enabled)

---@type integer?
local float_win = nil
---@type string?
local float_key = nil

---@return boolean
local function is_open()
    return float_win ~= nil and api.nvim_win_is_valid(float_win)
end

local function close()
    if is_open() then
        api.nvim_win_close(float_win --[[@as integer]], true)
    end

    float_win, float_key = nil, nil
end

---Diagnostics under the cursor, plus what's needed to position and compare them
---@return vim.Diagnostic[]
---@return string
---@return string
---@return integer
---@return integer
local function at_cursor()
    local buf = api.nvim_get_current_buf()
    local pos = api.nvim_win_get_cursor(0)
    local lnum, col = pos[1] - 1, pos[2]
    local line = api.nvim_get_current_line()

    ---@type vim.Diagnostic[]
    local found = vim.tbl_filter(function(d)
        return (lnum ~= d.lnum or col >= math.min(d.col, string.len(line) - 1))
            and ((d.lnum == d.end_lnum and d.col == d.end_col)
                or lnum ~= d.end_lnum or col < d.end_col)
    end, vim.diagnostic.get(buf, { lnum = lnum }))

    local parts = { buf, lnum }
    for _, d in ipairs(found) do
        vim.list_extend(parts, { d.lnum, d.col, d.end_lnum, d.end_col, d.severity, d.message })
    end
    return found, table.concat(parts, '\0'), line, lnum, col
end

local function show()
    local found, key, line, lnum, col = at_cursor()
    if is_open() and key == float_key then return end
    close()
    if #found == 0 then return end

    local start = math.huge
    for _, d in ipairs(found) do
        start = math.min(start, d.lnum == lnum and d.col or 0)
    end

    ---@param n integer
    ---@return integer
    local function width(n)
        return api.nvim_strwidth(line:sub(1, n))
    end

    local _, win = vim.diagnostic.open_float({
        scope = 'cursor',
        focus = false,
        close_events = { 'InsertEnter', 'BufLeave', 'WinLeave' },
        offset_x = width(start) - width(col),
    })

    float_win, float_key = win, win and key or nil
end

api.nvim_create_autocmd({ 'CursorHold', 'InsertLeave' }, {
    group = augroup,
    callback = function()
        if diagnostic_enabled then
            show()
        end
    end,
})

-- Only refresh a float that is already open
api.nvim_create_autocmd({ 'CursorMoved', 'DiagnosticChanged' }, {
    group = augroup,
    callback = function()
        if diagnostic_enabled and is_open() then
            if api.nvim_get_mode().mode == 'n' then
                show()
            else
                close()
            end
        end
    end,
})

require('utils').keys.set('n', '<leader>dT', function()
    if diagnostic_enabled then close() end
    diagnostic_enabled = not diagnostic_enabled
    vim.diagnostic.enable(diagnostic_enabled)
end, { desc = 'Diagnostics: Toggle diagnostics', })
