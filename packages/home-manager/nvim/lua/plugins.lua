
-- LSP

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      diagnostics = { globals = { 'vim' } },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME, vim.fn.stdpath('config') },
      },
    },
  },
})

vim.lsp.config('vtsls', {
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' },
  settings = {
    vtsls = {
      tsserver = {
        globalPlugins = {
          {
            name = '@vue/typescript-plugin',
            location = vim.fn.readfile(vim.fn.stdpath('data') .. '/vue-plugin-path')[1],
            languages = { 'vue' },
            configNamespace = 'typescript',
          },
        },
      },
    },
  },
})

vim.lsp.enable('ts_ls')
vim.lsp.enable('emmet_ls')
vim.lsp.enable({"vtsls", "vue_ls"})
vim.lsp.enable('lua_ls')
vim.lsp.enable('html')
vim.lsp.enable('cssls')
vim.lsp.enable('clangd')
vim.lsp.enable('asm_lsp')
vim.lsp.enable("vim-glsl")
vim.lsp.enable('rust_analyzer');
vim.lsp.enable('pyright');
vim.lsp.enable('clangd');
vim.lsp.enable('rnix');

-- CMP supported by lsp --

local cmp = require("cmp")

cmp.setup({
  snippet = {
    expand = function(args)
      require("luasnip").lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = cmp.mapping.select_next_item(),
    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
  }),
  sources = {
    { name = "nvim_lsp" },
    { name = "buffer" },
    { name = "path" },
    { name = "luasnip" },
  },
})

-- prettier setup --

require("conform").setup({
  formatters_by_ft = {
    javascript = { "prettier" },
    typescript = { "prettier" },
    vue = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    c = { "clang_format" },
    cpp = { "clang_format" },
  },
})

vim.keymap.set("n", "<leader>f", function()
  require("conform").format({ async = true })
end)

-- DAP config -- 

local dap = require("dap")

dap.adapters.lldb = {
  type = "executable",
  command = "lldb-vscode",
  name = "lldb"
}

dap.configurations.cpp = {
  {
    name = "Launch",
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
  },
}

dap.configurations.c = dap.configurations.cpp

-- BufferLine --
require("bufferline").setup({})

vim.keymap.set("n", "<S-l>", ":BufferLineCycleNext<CR>")
vim.keymap.set("n", "<S-h>", ":BufferLineCyclePrev<CR>")
vim.keymap.set("n", "<leader>bd", ":bdelete<CR>")


-- Neo Tree (explorer) --
require("neo-tree").setup({
	source_selector = {
		winbar = true,
		statusline = false
	}
})

-- Notifications --

require("notify").setup({})
vim.notify = require("notify")

-- STATUS LINE BEFORE I PUT IT INTO TMUX
require('lualine').setup({})

require("ibl").setup({
  indent = {
    char = "│",
  },
  scope = {
    enabled = true,
  },
})

-- require("vim-tpipeline").setup({})
require("noice").setup({})
require("autoclose").setup({})
