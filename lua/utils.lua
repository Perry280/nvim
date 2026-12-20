local M = {
    keys = {},
    log = {},
    terminal = {},
    treesitter = {},
    windows = {},
}

-- KEYS

---@type vim.keymap.set.Opts
M.keys.default_opts = { noremap = true, silent = true, }

---@param mode string | string[]
---@param lhs string
---@param rhs string | function
---@param opts? vim.keymap.set.Opts
function M.keys.set(mode, lhs, rhs, opts)
    opts = opts
        and vim.tbl_deep_extend('force', M.keys.default_opts, opts)
        or M.keys.default_opts

    vim.keymap.set(mode, lhs, rhs, opts)
end

-- LOG

---@type integer
M.log.max_size = 10 * 1024 * 1024

---@param max_size? integer
function M.log.trim(max_size)
    max_size = max_size or M.log.max_size
    assert(max_size >= 0, 'utils: log.trim: max_size must be a non negative integer')

    local state_dir = vim.fn.stdpath('state')

    for name, type in vim.fs.dir(state_dir) do
        if type == 'file' and name:match('%.log$') then
            local path = state_dir .. '/' .. name
            local stat = vim.uv.fs_stat(path)

            if stat and stat.size > max_size then
                local fd = vim.uv.fs_open(path, 'w', tonumber('666', 8))

                if fd then
                    vim.uv.fs_close(fd)
                    vim.notify(("Log file trimmed\nLog: %s\nSize: %d"):format(path, stat.size))
                end
            end
        end
    end
end

-- TERMINAL

---@param size? number
---@return vim.api.keyset.win_config
local function horizontal_window_config(size)
    ---@type vim.api.keyset.win_config
    return { split = 'below', height = M.windows.height(size), }
end

---@param size? number
---@return vim.api.keyset.win_config
local function vertical_window_config(size)
    ---@type vim.api.keyset.win_config
    return { split = 'right', width = M.windows.width(size), }
end

---@param size? number
---@return vim.api.keyset.win_config
local function floating_window_config(size)
    size = size or M.windows.fallback_window_size
    local padding = size > 1 and size or (1 - size) / 2
    ---@type vim.api.keyset.win_config
    return {
        border = 'single',
        relative = 'win',
        row = M.windows.height(padding),
        col = M.windows.width(padding),
        height = M.windows.height(size),
        width = M.windows.width(size),
    }
end

---@alias TerminalPosition 'horizontal' | 'vertical' | 'floating'

---@param position TerminalPosition
---@param size? number
function M.terminal.open_term(position, size)
    local win_config_functions = {
        horizontal = horizontal_window_config,
        vertical = vertical_window_config,
        floating = floating_window_config,
    }

    assert(win_config_functions[position] ~= nil, 'utils: terminal.open_term: Invalid position.')

    local win_config = win_config_functions[position](size)

    local bufnr = vim.api.nvim_create_buf(false, false)
    if bufnr == 0 then
        error('utils: terminal.open_term: Could not create terminal buffer')
    end

    win_config.win = vim.api.nvim_get_current_win()
    local winnr = vim.api.nvim_open_win(bufnr, true, win_config)
    if winnr == 0 then
        vim.api.nvim_buf_delete(bufnr, { force = true, unload = false })
        error('utils: terminal.open_term: Could not open terminal windows')
    end
    vim.api.nvim_set_current_buf(bufnr)

    -- local jobnr = vim.fn.jobstart(vim.o.shell, { term = true, })
    -- if jobnr == 0 or jobnr == -1 then
    --     vim.api.nvim_win_close(winnr, true)
    --     vim.api.nvim_buf_delete(bufnr, { force = true, unload = false })
    --     if jobnr == 0 then
    --         error('utils: terminal.open_term: Could not start terminal: jobstart() arguments are invalid')
    --     elseif jobnr == -1 then
    --         error('utils: terminal.open_term: Could not start terminal: jobstart() argument {cmd} cannot be executed')
    --     end
    -- end
    vim.cmd.terminal()

    vim.cmd.startinsert()
end

-- TREESITTER

---@param langs string[]
---@param ft string
---@return string | nil
function M.treesitter.lang_for(langs, ft)
    local lang = vim.treesitter.language.get_lang(ft)
    return (lang and vim.list_contains(langs, lang)) and lang or nil
end

-- WINDOWS

---@type number
M.windows.fallback_window_size = 1 / 3

---@alias WindowPosition 'horizontal' | 'vertical'

---@param position WindowPosition
---@param size? number
---@return integer
local function compute_size(position, size)
    size = size or M.windows.fallback_window_size
    local available_space = {
        horizontal = vim.o.lines,
        vertical = vim.o.columns,
    }

    assert(size > 0, 'utils: compute_size: Window size must be greater than 0.')
    assert(available_space[position] ~= nil, 'utils: compute_size: Invalid direction.')


    if size < 1 then
        return math.floor(available_space[position] * size)
    else
        assert(
            size <= available_space[position],
            'utils: compute_size: Requested window size is too large.'
        )
        return math.floor(size)
    end
end

---@param size? number
---@return integer
function M.windows.height(size)
    return compute_size('horizontal', size)
end

---@param size? number
---@return integer
function M.windows.width(size)
    return compute_size('vertical', size)
end

return M
