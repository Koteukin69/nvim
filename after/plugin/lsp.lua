local servers = {
  "lua_ls",
  "bashls",
  "clangd",
  "cssls",
  "dockerls",
  "emmet_language_server",
  "eslint",
  "html",
  "jsonls",
  "csharp_ls",
  "basedpyright",
  "ruff",
  "tailwindcss",
  "ts_ls",
  "prismals",
  "rust_analyzer",
}

vim.filetype.add({
  extension = {
    pyj = "python",
  },
})

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = {
    border = "rounded",
  },
})

vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
    },
  },
})

vim.lsp.config("ts_ls", {
  before_init = function(params)
    params.initializationOptions.tsserver = {
      fallbackPath = vim.fs.dirname(vim.fn.exepath("tsc")) .. "/../typescript/lib",
    }
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local function map(modes, lhs, rhs, desc)
      vim.keymap.set(modes, lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
    end

    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>d", vim.lsp.buf.definition, "Go to definition")
    map("n", "<leader>D", vim.lsp.buf.references, "References")
    map("n", "K", vim.lsp.buf.hover, "Hover")
    map("n", "<leader>r", vim.lsp.buf.rename, "Rename")
  end,
})

require("config.mise").install(function()
  vim.lsp.enable(servers)
end)
