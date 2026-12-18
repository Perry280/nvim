---@meta



---@class (exact) _.clangd.settings.compilationDatabaseChanges.CompileCommand
---@field workingDirectory? string
---@field compilationCommand? string[]



---Provides compile commands for files.
---Keys are file paths.
---@alias _.clangd.settings.compilationDatabaseChanges { [string]: _.clangd.settings.compilationDatabaseChanges.CompileCommand }



---@class (exact) clangd.settings
---@field compilationDatabaseChanges? _.clangd.settings.compilationDatabaseChanges



---@class (exact) clangd.init_options
---Enables receiving `textDocument/clangd.fileStatus` notifications.
---@field clangdFileStatus? boolean
---Provides compile commands for files.
---Keys are file paths.
---@field compilationDatabaseChanges? _.clangd.settings.compilationDatabaseChanges
---Specifies the directory containing the compilation database (e.g. `compile_commands.json`).
---This path will be used for all files, instead of searching their ancestor directories.
---@field compilationDatabasePath? string
---Controls the flags used when no specific compile command is found.
---The compile command will be approximately `clang $FILE $fallbackFlags` in this case.
---@field fallbackFlags? string[]
