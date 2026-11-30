local ignored = {
    TelescopePrompt = true,
    TelescopePromptBorder = true,
    TelescopeResults = true,
}

vim.api.nvim_create_autocmd("FileType", {
    desc = "Enable spell-check for editable buffers",
    group = vim.api.nvim_create_augroup("ovf-buf-spellcheck", { clear = true }),
    callback = function(args)
        local filetype = args.match

        if ignored[filetype] then
            return
        end

        local win = vim.api.nvim_get_current_win()
        vim.wo[win].spell = true
        vim.bo[args.buf].spelllang = "en_us"
    end,
})
