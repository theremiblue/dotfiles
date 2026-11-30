local function buffer_not_empty()
    return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
end

local function hide_in_width()
    return vim.fn.winwidth(0) > 80
end

require("lualine").setup({
    options = {
        disabled_filetypes = {},
        component_separators = "",
        section_separators = "",
        theme = "base16",
    },
    sections = {
        lualine_a = {
            {
                "mode",
                fmt = function(s)
                    return "∛ " .. s
                end,
            },
        },
        lualine_b = {
            { "filesize", cond = buffer_not_empty },
            { "filename", cond = buffer_not_empty },
        },
        lualine_c = {
            { "o:encoding", fmt = string.upper, cond = hide_in_width },
            { "branch", icon = "" },
        },
        lualine_x = {
            {
                "diagnostics",
                sources = { "nvim_diagnostic" },
                symbols = { error = " ", warn = " ", info = " " },
            },
            { "filetype" },
        },
        lualine_y = {},
        lualine_z = { "location" },
    },
    inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {},
        lualine_x = {},
        lualine_y = {},
        lualine_z = {},
    },
})
