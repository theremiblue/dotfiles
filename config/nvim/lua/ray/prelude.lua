if vim.fn.has("nvim-0.11") == 0 then
    local v = vim.version()
    vim.notify(string.format("Neovim 0.11+ required. Current: %d.%d.%d", v.major, v.minor, v.patch), vim.log.levels.ERROR)
    return
end

vim.cmd.source(vim.fn.stdpath("config") .. "/vimrc.vim")
