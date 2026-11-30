require('blink.cmp').setup({
    completion = {
        trigger = {
            show_in_snippet = false,
        },
        documentation = {
            auto_show = true,
        },
        menu = {
            border = "rounded",
            max_height = 10,
            draw = {
                gap = 2,
                padding = 1,
                columns = {
                    { "kind_icon", "label", gap = 1 },
                    { "kind", "source_name" },
                },
            },
        },
    },

    fuzzy = {
        sorts = { "score", "sort_text" },
    },

    signature = { enabled = true },

    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
            snippets = { score_offset = 100 },
            lsp = { score_offset = 50 },
            path = { score_offset = 10 },
            buffer = { score_offset = 5 },
        },
    },

    keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "accept", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },
        ["<C-k>"] = { "snippet_forward", "fallback" },
        ["<C-j>"] = { "snippet_backward", "fallback" },
    },

    snippets = { preset = "luasnip" },
})
