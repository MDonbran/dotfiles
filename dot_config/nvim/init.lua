-- init.lua - Minimalist config (mejorado, sin tree-sitter)

-- Basic options
local opt        = vim.opt
local o          = vim.o
local g          = vim.g

-- Leader (plugin-needed)
g.mapleader      = " "
g.maplocalleader = " "

-- Generic identation
o.expandtab      = true
o.shiftwidth     = 4
o.tabstop        = 4
o.softtabstop    = 4
o.smartindent    = true

-- Termguicolors
o.termguicolors  = true

-- Search
o.ignorecase     = true
o.smartcase      = true

-- Minimal UI
o.number         = true
o.numberwidth    = 2
o.ruler          = false
o.showmode       = false
o.signcolumn     = "yes"
o.cursorline     = true
o.cursorlineopt  = "number"

-- System clipboard
o.clipboard      = "unnamedplus"

-- Splits
o.splitbelow     = true
o.splitright     = true

-- Persistent undo
o.undofile       = true

-- No swap/backup
o.swapfile       = false
o.backup         = false

-- Timeout
o.timeoutlen     = 500

-- No initial messages
opt.shortmess:append("sI")

-- Deshabilitar netrw
g.loaded_netrw       = 1
g.loaded_netrwPlugin = 1

-- Generic diagnostics
vim.diagnostic.config({
    virtual_text     = false,
    signs            = true,
    underline        = false,
    update_in_insert = false,
    severity_sort    = true,
})

-- Plugins (native vim.pack)
vim.pack.add({
    -- File browser
    "https://github.com/nvim-tree/nvim-tree.lua",
    "https://github.com/nvim-tree/nvim-web-devicons",

    -- Fuzzy finder
    "https://github.com/nvim-telescope/telescope.nvim",
    "https://github.com/nvim-lua/plenary.nvim",

    -- Autocomplete
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },

    -- Syntax highlighting (reemplaza tree-sitter)
    "https://github.com/sheerun/vim-polyglot",

    -- Git
    "https://github.com/lewis6991/gitsigns.nvim",

    -- Formatting
    "https://github.com/stevearc/conform.nvim",

    -- LSP/formatters/linters (solo mason, sin mason-lspconfig)
    "https://github.com/williamboman/mason.nvim",

    -- Java (nvim-jdtls sigue siendo necesario para Java)
    "https://github.com/mfussenegger/nvim-jdtls",
})

-- Plugin config

-- nvim-tree
require("nvim-tree").setup()

vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
vim.keymap.set("n", "<leader>ef", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Find current file in tree" })

-- telescope
require("telescope").setup({
    defaults = {
        file_ignore_patterns = { "node_modules", ".git/" },
    },
})
local builtin = require("telescope.builtin")

vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>gf", builtin.git_files, { desc = "Git files" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })

-- blink.cmp (autocomplete)
require("blink.cmp").setup({
    keymap     = { preset = "enter" },
    sources    = { default = { "lsp", "path", "buffer" } },
    completion = {
        trigger = {
            show_on_keyword           = true,
            show_on_trigger_character = true,
        },
    },
})

-- gitsigns
require("gitsigns").setup()

-- conform
require("conform").setup({
    formatters_by_ft = {
        lua    = { "stylua" },
        python = { "ruff_format" },
        rust   = { "rustfmt" },
        c      = { "clang-format" },
        cpp    = { "clang-format" },
        java   = { "google-java-format" },
    },
    format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback",
    },
})

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
    require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

-- mason (solo gestor de binarios, sin mason-lspconfig)
require("mason").setup()

-- Keymap diagnóstico manual
vim.keymap.set("n", "<leader>dd", vim.diagnostic.open_float, { desc = "Line diagnostics" })

-- Generic LSP (API nativa de Neovim 0.12)
local capabilities = require("blink.cmp").get_lsp_capabilities(
    vim.lsp.protocol.make_client_capabilities()
)

vim.lsp.config("*", {
    capabilities = capabilities,
})

-- Lua LSP config
vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
                checkThirdParty = false,
                library = vim.api.nvim_get_runtime_file("", true),
            },
            telemetry = { enable = false },
        },
    },
})

-- Enabled LSP servers
vim.lsp.enable({
    "lua_ls",
    "clangd",
    "rust_analyzer",
})

-- LSP keymaps
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local buf = ev.buf
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "Go to definition" })
        vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = buf, desc = "Hover" })
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = buf, desc = "Rename" })
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = buf, desc = "Code action" })
        vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = buf, desc = "References" })
    end,
})

-- Java (nvim-jdtls)
local jdtls = require("jdtls")
local jdtls_group = vim.api.nvim_create_augroup("Jdtls", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
    pattern = "java",
    callback = function()
        local root_dir = require("jdtls.setup").find_root({ ".git", "mvnw", "gradlew", "pom.xml" })
        if not root_dir then return end

        local jdtls_path = require("mason-registry").get_package("jdtls"):get_install_path()
        local launcher_jar = vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")

        jdtls.start_or_attach({
            cmd = {
                "java",
                "-Declipse.application=org.eclipse.jdt.ls.core.id1",
                "-Dosgi.bundles.defaultStartLevel=4",
                "-Declipse.product=org.eclipse.jdt.ls.core.product",
                "-jar", launcher_jar,
                "-configuration", jdtls_path .. "/config_linux",
                "-data", vim.fn.stdpath("cache") .. "/jdtls-workspace",
            },
            root_dir = root_dir,
            capabilities = capabilities,
            settings = {
                java = {
                    signatureHelp = { enabled = true },
                    completion = {
                        favoriteStaticMembers = {
                            "org.hamcrest.MatcherAssert.assertThat",
                            "org.hamcrest.Matchers.*",
                            "org.junit.jupiter.api.Assertions.*",
                        },
                    },
                },
            },
        })
    end,
    group = jdtls_group,
})

-- General autocmds

-- Last position at file opening
vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(0) then
            vim.api.nvim_win_set_cursor(0, mark)
        end
    end,
})

-- Rename terminal buffers
vim.api.nvim_create_autocmd("TermOpen", {
    callback = function()
        pcall(vim.api.nvim_buf_set_name, 0, "term: " .. vim.fn.getcwd())
    end,
})

vim.api.nvim_create_autocmd("DirChanged", {
    pattern = "global",
    callback = function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if vim.bo[buf].buftype == "terminal" then
                pcall(vim.api.nvim_buf_set_name, buf, "term: " .. vim.fn.getcwd())
            end
        end
    end,
})

-- UI2 (modern messages)
require("vim._core.ui2").enable()
