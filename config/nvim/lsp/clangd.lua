return {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--enable-config",
        "--all-scopes-completion",
        "--header-insertion=iwyu",
        "--completion-style=detailed"
    },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
    capabilities = {
        offsetEncoding = { "utf-8", "utf-16" },
    },
}
