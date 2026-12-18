---@meta



---@class clangd.symbolInfo.SymbolDetails
---@field name string The unqualified name of the symbol
---@field containerName string | vim.NIL The enclosing namespace, class, etc. (without trailing ::)
---@field usr string The clang-specific “unified symbol resolution” identifier
---@field id? string The clangd-specific opaque symbol ID



---@class (exact) _.clangd.settings.Clangd.compilationDatabaseChanges.CompileCommand
---@field workingDirectory? string
---@field compilationCommand? string[]



---Provides compile commands for files.
---Keys are file paths.
---@alias _.clangd.settings.Clangd.compilationDatabaseChanges { string: _.clangd.settings.Clangd.compilationDatabaseChanges.CompileCommand }



---@class (exact) _.clangd.settings.Clangd.InactiveRegions
---Opacity of inactive regions (used only if clangd.inactiveRegions.useBackgroundHighlight=false)
---
---```lua
---default = 0.55
---```
---@field opacity? number
---Use a background highlight rather than opacity to identify inactive preprocessor regions.
---@field useBackgroundHighlight? boolean



---@class (exact) _.clangd.settings.Clangd
---Arguments for clangd server.
---
---```lua
---default = {}
---```
---@field arguments? string[]
---Check for language server updates on startup.
---@field checkUpdates? boolean
---@field compilationDatabaseChanges? _.clangd.settings.Clangd.compilationDatabaseChanges
---Warn about conflicting extensions and suggest disabling them.
---
---```lua
---default = true
---```
---@field detectExtensionConflicts? boolean
---Enable clangd language server features
---
---```lua
---default = true
---```
---@field enable? boolean
---Enable code completion provided by the language server
---
---```lua
---default = true
---```
---@field enableCodeCompletion? boolean
---Enable hovers provided by the language server
---
---```lua
---default = true
---```
---@field enableHover? boolean
---Extra clang flags used to parse files when no compilation database is found.
---
---```lua
---default = {}
---```
---@field fallbackFlags? string[]
---@field inactiveRegions? _.clangd.settings.Clangd.InactiveRegions
---What to do when clangd configuration files are changed. Ignored for clangd 12+, which can reload such files itself; however, this can be overridden with clangd.onConfigChangedForceEnable.
---
---```lua
---default = "prompt"
---```
---@field onConfigChanged? "prompt" | "restart" | "ignore"
---Force enable of "On Config Changed" option regardless of clangd version.
---@field onConfigChangedForceEnable? boolean
---The path to clangd executable, e.g.: /usr/bin/clangd.
---
---```lua
---default = "clangd"
---```
---@field path? string
---Auto restart clangd (up to 4 times) if it crashes.
---
---```lua
---default = true
---```
---@field restartAfterCrash? boolean
---Enable semantic highlighting in clangd.
---
---```lua
---default = true
---```
---@field semanticHighlighting? boolean
---Always rank completion items on the server as you type. This produces more accurate results at the cost of higher latency than client-side filtering.
---
---```lua
---default = true
---```
---@field serverCompletionRanking? boolean
---Names a file that clangd should log a performance trace to, in chrome trace-viewer JSON format.
---@field trace? string
---Allows the path to be a script e.g.: clangd.sh.
---@field useScriptAsExecutable? boolean



---@class (exact) clangd.settings
---@field clangd? _.clangd.settings.Clangd



---@class (exact) clangd.init_options
---Enables receiving `textDocument/clangd.fileStatus` notifications.
---@field clangdFileStatus? boolean
---Provides compile commands for files.
---Keys are file paths.
---@field compilationDatabaseChanges? _.clangd.settings.Clangd.compilationDatabaseChanges
---Specifies the directory containing the compilation database (e.g. `compile_commands.json`).
---This path will be used for all files, instead of searching their ancestor directories.
---@field compilationDatabasePath? string
---Controls the flags used when no specific compile command is found.
---The compile command will be approximately `clang $FILE $fallbackFlags` in this case.
---@field fallbackFlags? string[]
