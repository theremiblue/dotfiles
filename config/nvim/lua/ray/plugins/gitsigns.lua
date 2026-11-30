require("gitsigns").setup({
    numhl = true,
    current_line_blame_opts = {
        delay = 500,
    },
    current_line_blame_formatter = "<abbrev_sha> <author>, <author_time:%R> - <summary>",
    preview_config = {
        border = "rounded",
    },
})

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("ray.gitsigns", { clear = true }),
    callback = function()
        vim.api.nvim_set_hl(0, "GitSignsAdd", { link = "DiffAdd" })
        vim.api.nvim_set_hl(0, "GitSignsChange", { link = "DiffChange" })
        vim.api.nvim_set_hl(0, "GitSignsDelete", { link = "DiffDelete" })
        vim.api.nvim_set_hl(0, "GitSignsAddLn", { link = "DiffAdd" })
        vim.api.nvim_set_hl(0, "GitSignsChangeLn", { link = "DiffChange" })
        vim.api.nvim_set_hl(0, "GitSignsDeleteLn", { link = "DiffDelete" })
    end,
})
