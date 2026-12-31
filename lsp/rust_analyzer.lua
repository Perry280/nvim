---@param bufnr integer
local function reload_workspace(bufnr)
    local clients = vim.lsp.get_clients({ bufnr = bufnr, name = 'rust_analyzer' })

    for _, client in ipairs(clients) do
        vim.notify('[rust-analyzer] Reloading Cargo Workspace')
        local method_name = 'rust-analyzer/reloadWorkspace'

        client:request(
            method_name --[[@as LspRequest]],
            nil,
            function(err)
                if err then error(tostring(err)) end
                vim.notify('[rust-analyzer] Cargo workspace reloaded')
            end,
            0
        )
    end
end

---@param command string
---@return boolean
local function executable_exists(command)
    local exists = vim.fn.executable(command) == 1

    if not exists then
        vim.notify_once(('[rust-analyzer] %s not found.'):format(command), vim.log.levels.WARN)
    end

    return exists
end

---@return string?
local function user_sysroot_src()
    return vim.tbl_get(
        vim.lsp.config['rust_analyzer'],
        'settings',
        'rust-analyzer',
        'cargo',
        'sysrootSrc'
    )
end

---@type { [string]: string | false }
local sysroot_cache = {}

---@return string?
local function default_sysroot_src()
    local sysroot = vim.tbl_get(
        vim.lsp.config['rust_analyzer'],
        'settings',
        'rust-analyzer',
        'cargo',
        'sysroot'
    )

    if not sysroot then
        local cwd = vim.fn.getcwd()
        if sysroot_cache[cwd] == nil then
            local ok, result = pcall(function()
                return vim.system({ 'rustc', '--print', 'sysroot' }, {
                    text = true,
                    env = { RUSTUP_AUTO_INSTALL = '0' }
                }):wait()
            end)
            sysroot_cache[cwd] = ok
                and result.code == 0
                and result.stdout
                and vim.trim(result.stdout)
                or false
        end
        sysroot = sysroot_cache[cwd] or nil
    end

    return sysroot and vim.fs.joinpath(sysroot, 'lib/rustlib/src/rust/library') or nil
end

---@type { [string]: string }
local workspace_cache = {}

---@param fname string
---@return string?
local function is_library(fname)
    local home = os.getenv('CARGO_HOME') or vim.fs.normalize(vim.env.HOME)
    local toolchains = home .. '/.rustup/toolchains'
    local registry = home .. '/.cargo/registry/src'
    local git_registry = home .. '/.cargo/git/checkouts'
    local sysroot_src = user_sysroot_src() or default_sysroot_src()

    for _, item in ipairs({ toolchains, registry, git_registry, sysroot_src }) do
        if item and vim.fs.relpath(item, fname) then
            local clients = vim.lsp.get_clients({ name = 'rust_analyzer' })
            return #clients > 0 and clients[#clients].config.root_dir or nil
        end
    end
end

---@type vim.lsp.Config
return {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_dir = function(bufnr, on_dir)
        if not executable_exists('cargo') then return end

        local fname = vim.api.nvim_buf_get_name(bufnr)
        local reused_dir = is_library(fname)
        if reused_dir then
            on_dir(reused_dir)
            return
        end

        local cargo_crate_dir = vim.fs.root(fname, { 'Cargo.toml' })
        if cargo_crate_dir == nil then
            on_dir(
                vim.fs.root(fname, { 'rust-project.json' })
                or vim.fs.dirname(vim.fs.find('.git', { path = fname, upward = true })[1])
            )
            return
        end

        if workspace_cache[cargo_crate_dir] then
            on_dir(workspace_cache[cargo_crate_dir])
            return
        end

        ---@type string?
        local cargo_workspace_root = nil
        local cmd = {
            'cargo',
            'metadata',
            '--no-deps',
            '--format-version',
            '1',
            '--manifest-path',
            cargo_crate_dir .. '/Cargo.toml',
        }

        vim.system(cmd, { text = true, env = { RUSTUP_AUTO_INSTALL = '0' } }, function(output)
            if output.code == 0 then
                if output.stdout then
                    local result = vim.json.decode(output.stdout)
                    if result['workspace_root'] then
                        cargo_workspace_root = vim.fs.normalize(result['workspace_root'])
                    end
                end

                workspace_cache[cargo_crate_dir] = cargo_workspace_root or cargo_crate_dir
                on_dir(cargo_workspace_root or cargo_crate_dir)
            else
                vim.schedule(function()
                    vim.notify(('[rust_analyzer] cmd failed with code %d: %s\n%s')
                        :format(output.code, cmd, output.stderr))
                end)
            end
        end)
    end,
    capabilities = {
        experimental = {
            serverStatusNotification = true,
            commands = {
                commands = {
                    'rust-analyzer.showReferences',
                    'rust-analyzer.runSingle',
                    'rust-analyzer.debugSingle',
                },
            },
        },
    },
    ---@type rust_analyzer.settings
    settings = {
        ['rust-analyzer'] = {
            completion = {
                fullFunctionSignatures = { enable = false, },
            },
            diagnostics = {
                enable = true,
                styleLints = { enable = true, },
            },
            lens = {
                debug = { enable = true },
                enable = true,
                implementations = { enable = true },
                references = {
                    adt = { enable = true },
                    enumVariant = { enable = true },
                    method = { enable = true },
                    trait = { enable = true },
                },
                run = { enable = true },
                updateTest = { enable = true },
            },
        },
    },
    before_init = function(init_params, config)
        if config.settings and config.settings['rust-analyzer'] then
            init_params.initializationOptions = config.settings['rust-analyzer']
        end

        vim.lsp.commands['rust-analyzer.runSingle'] = function(command)
            ---@type rust_analyzer.defs.CargoRunnableArgs
            local r_args = command.arguments[1].args
            local cmd = { 'cargo', unpack(r_args.cargoArgs) }

            if r_args.executableArgs and #r_args.executableArgs > 0 then
                vim.list_extend(cmd, { '--', unpack(r_args.executableArgs) })
            end

            local result = vim.system(cmd, { cwd = r_args.cwd, env = r_args.environment }):wait()

            if result.code == 0 then
                vim.notify(result.stdout, vim.log.levels.INFO)
            else
                vim.notify(result.stderr, vim.log.levels.ERROR)
            end
        end
    end,
    on_attach = function(_, bufnr)
        vim.api.nvim_buf_create_user_command(bufnr, 'LspCargoReload', function()
            reload_workspace(bufnr)
        end, { desc = 'rust-analyzer: Reload current cargo workspace' })

        require('utils').keys.set('n', '<leader>grR', function()
            reload_workspace(bufnr)
        end, { buf = bufnr, desc = 'rust-analyzer: Reload current cargo workspace', })
    end,
}
