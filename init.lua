local ts = {
    lua        = "lua",
    python     = "python",
    javascript = "javascript",
    typescript = "typescript",
    html       = "html",
    css        = "css",
    json       = "json",
    sh         = "bash",
    zig        = "zig",
    c          = "c",
    cpp        = "cpp",
    rust       = "rust",
    racket     = "racket",
    blood      = "blood",
}

vim.g.mapleader = " "
vim.g.fff = { lazy_sync = true, debug = { enabled = true, show_scores = true } }
vim.g.lean_config = { mappings = true }

vim.filetype.add({
    extension = {
        blood = "blood",
    },
})

vim.api.nvim_create_autocmd("User", {
    pattern = "TSUpdate",
    callback = function()
        require("nvim-treesitter.parsers").blood = {
            install_info = { url = "https://github.com/anomalyco/tree-sitter-blood" },
        }
    end,
})

vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("pack_changed", { clear = true }),
    callback = function(ev)
        local data = ev.data
        local name = data.spec.name
        if data.kind ~= "install" and data.kind ~= "update" then return end
        if name == "fff" then
            if not data.active then vim.cmd.packadd("fff") end
            require("fff.download").download_or_build_binary()
        end
        if name == "nvim-treesitter" then
            if not data.active then vim.cmd.packadd("nvim-treesitter") end
            vim.cmd.TSUpdate()
        end
    end
})

vim.api.nvim_create_autocmd("FileType", {
    group    = vim.api.nvim_create_augroup("ts_start", { clear = true }),
    pattern  = vim.tbl_keys(ts),
    callback = function(ev)
        local ok, err = pcall(vim.treesitter.start, ev.buf, ts[ev.match])
        if not ok then vim.notify("treesitter: " .. tostring(err), vim.log.levels.WARN) end
        if ok then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.wo[0][0].foldlevel = 99
        end
    end
})

local b = 'https://github.com/'
vim.pack.add({
  b .. 'nvim-treesitter/nvim-treesitter',
  b .. 'dmtrKovalenko/fff',
  b .. 'nvim-tree/nvim-web-devicons',
  b .. 'folke/snacks.nvim',
  b .. 'Julian/lean.nvim',
  b .. 'neovim/nvim-lspconfig',
  b .. 'benknoble/scribble.vim',
})

require("snacks").setup( {image = { enabled = true }} )
require("nvim-treesitter").install(vim.tbl_values(ts))

vim.lsp.config("lua_ls", {
    on_init = function(client)
        local ws = client.workspace_folders and client.workspace_folders[1]
        if ws and ws.name ~= vim.fn.stdpath("config")
            and (vim.uv.fs_stat(ws.name .. "/.luarc.json") or vim.uv.fs_stat(ws.name .. "/.luarc.jsonc")) then
            return
        end
        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua --[[@as table]], {
            runtime   = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
            workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
        })
    end,
})
vim.lsp.config("blood", {
    cmd = { vim.fn.exepath("blood") ~= "" and "blood" or vim.fn.expand("~/.blood/bin/blood"), "lsp" },
    filetypes = { "blood" },
    root_dir = function(bufnr, on_dir)
        local root = vim.fs.root(bufnr, "workspace.blood")
            or vim.fs.root(bufnr, "package.blood")
            or vim.fs.root(bufnr, ".git")
        if root then on_dir(root) end
    end,
})
vim.lsp.config("racket_langserver", {
    filetypes = { "racket", "scribble" },
    root_dir = function(bufnr, on_dir)
        -- Article bodies read with scribble/reader have no module header.
        if vim.bo[bufnr].filetype == "scribble" then
            local first = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
            if not first:match("^#lang%s") and not first:match("^#reader%s") then return end
        end
        on_dir(vim.fs.root(bufnr, { "info.rkt", ".git" }))
    end,
})
vim.lsp.enable({ "pyrefly", "rust_analyzer", "tsc", "html", "cssls", "lua_ls", "blood", "racket_langserver" })

vim.o.termguicolors = true
vim.o.nu = true
vim.o.relativenumber = true
vim.o.clipboard = "unnamedplus"
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.swapfile = false
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.undofile = true
vim.o.undodir = os.getenv("HOME") .. "/.cache/nvim/undodir"
vim.fn.mkdir(vim.o.undodir, "p")
vim.o.list = true
vim.o.path = ".,,**"
vim.cmd("colorscheme retrobox")

local map = vim.keymap.set
map("v", "J", ":m '>+1<CR>gv=gv",     { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv",     { desc = "Move selection up" })
map("n", "<A-h>", ":below term<CR>i", { desc = "Open terminal below" })

map("n", "<leader>ff", function() require("fff").find_files() end, { desc = "FFF: Find files" })
map("n", "<leader>fg", function() require("fff").live_grep() end,  { desc = "FFF: Live grep" })
map({ "n", "x" }, "<leader>fw", function() require("fff").live_grep_under_cursor() end, { desc = "FFF: Grep word or selection" })

map("n", "<leader>dq", vim.diagnostic.setqflist,  { desc = "Diagnostics: all buffers to quickfix" })
map("n", "<leader>dl", vim.diagnostic.setloclist, { desc = "Diagnostics: this buffer to location list" })
