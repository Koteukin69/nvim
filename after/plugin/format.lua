local conform = require("conform")

local function has_config(buf, patterns)
  return vim.fs.root(buf, function(name)
    return vim.iter(patterns):any(function(pattern)
      return name:match(pattern) ~= nil
    end)
  end) ~= nil
end

local function buffer_indent(config_patterns, to_args)
  return function(_, ctx)
    if has_config(ctx.buf, config_patterns) then
      return {}
    end
    return to_args(not vim.bo[ctx.buf].expandtab, tostring(ctx.shiftwidth))
  end
end

local function csharpier_config(tabs, width)
  local path = ("%s/csharpier-%s-%s.json"):format(vim.fn.stdpath("cache"), tabs and "tabs" or "spaces", width)
  vim.fn.writefile({ vim.json.encode({ useTabs = tabs, indentSize = tonumber(width) }) }, path)
  return { "--config-path", path }
end

conform.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    sh = { "shfmt" },
    c = { "clang_format" },
    cpp = { "clang_format" },
    cs = { "csharpier" },
    python = { "ruff_format" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    javascriptreact = { "prettier" },
    typescriptreact = { "prettier" },
    html = { "prettier" },
    css = { "prettier" },
    scss = { "prettier" },
    json = { "prettier" },
    yaml = { "prettier" },
    markdown = { "prettier" },
  },

  formatters = {
    stylua = {
      prepend_args = buffer_indent({ "^%.?stylua%.toml$", "^%.editorconfig$" }, function(tabs, width)
        return { "--indent-type", tabs and "Tabs" or "Spaces", "--indent-width", width }
      end),
    },
    prettier = {
      prepend_args = buffer_indent({ "^%.prettierrc", "^prettier%.config%.", "^%.editorconfig$" }, function(tabs, width)
        return { "--use-tabs=" .. tostring(tabs), "--tab-width", width }
      end),
    },
    clang_format = {
      prepend_args = buffer_indent({ "^[._]clang%-format$" }, function(tabs, width)
        local style = "{BasedOnStyle: LLVM, IndentWidth: %s, TabWidth: %s, UseTab: %s}"
        return { "--style=" .. style:format(width, width, tabs and "ForIndentation" or "Never") }
      end),
    },
    ruff_format = {
      prepend_args = buffer_indent({ "^%.?ruff%.toml$" }, function(tabs, width)
        return {
          "--config",
          "indent-width=" .. width,
          "--config",
          ("format.indent-style='%s'"):format(tabs and "tab" or "space"),
        }
      end),
    },
    csharpier = {
      append_args = buffer_indent({ "^%.csharpierrc", "^%.editorconfig$" }, csharpier_config),
    },
  },

  format_on_save = {
    timeout_ms = 1000,
    lsp_format = "fallback",
  },

  notify_no_formatters = false,
})

vim.keymap.set({ "n", "v" }, "<leader>f", function()
  conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
