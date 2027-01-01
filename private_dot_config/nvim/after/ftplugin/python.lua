-- :make runs the file, a traceback lands in the quickfix list
vim.cmd.compiler 'pyunit'
vim.bo.makeprg = (vim.fn.has 'win32' == 1 and 'python' or 'python3') .. ' %:S'
