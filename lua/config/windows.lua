require('utils').keys.set("t", "<C-d>", "<C-\\><C-N>:bd!<CR>", { desc = "Close terminal buffer" })

vim.o.shell        = vim.fn.executable('pwsh.exe') == 1 and 'pwsh.exe' or 'powershell.exe'

vim.o.shellcmdflag =
"-NoLogo -NonInteractive -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new(); \z
$PSDefaultParameterValues['Out-File:Encoding']='utf8'; \z
$PSStyle.OutputRendering='plaintext'; \z
Remove-Alias -Force -ErrorAction SilentlyContinue tee;"

vim.o.shellredir   = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
vim.o.shellpipe    = '2>&1 | %%{ "$_" } | tee %s; exit $LastExitCode'
vim.o.shellquote   = ""
vim.o.shellxquote  = ""
