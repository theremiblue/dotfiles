vim.o.sessionoptions =
    "blank,buffers,curdir,folds,help,"
    .. "tabpages,winsize,winpos,terminal,localoptions"

require("auto-session").setup({
    suppressed_dirs = { "~/", "~/Projects", "~/Downloads", "/" },
    session_lens = {
        load_on_setup = true,
        picker_opts = { border = true },
        previewer = false,
        mappings = {
            delete_session = { "i", "<C-D>" },
            alternate_session = { "i", "<C-S>" },
        },
    },
})
