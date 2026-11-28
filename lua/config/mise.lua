local root = vim.fn.stdpath("data") .. "/mise"
local mise = root .. "/bin/mise"

local mise_env = {
  HOME = root .. "/home",
  MISE_DATA_DIR = root .. "/data",
  MISE_CACHE_DIR = root .. "/cache",
  MISE_STATE_DIR = root .. "/state",
  MISE_CONFIG_DIR = root .. "/config",
  MISE_GLOBAL_CONFIG_FILE = vim.fn.stdpath("config") .. "/mise.toml",
}

local function run(args, on_exit)
  return vim.system({ mise, unpack(args) }, { cwd = root, env = mise_env, text = true }, on_exit)
end

local function load_env()
  for name, value in pairs(vim.json.decode(run({ "env", "--json" }):wait().stdout)) do
    vim.env[name] = value
  end
end

if not vim.uv.fs_stat(mise) then
  vim.fn.mkdir(mise_env.HOME, "p")
  vim.system({ "sh", "-c", "curl -fsSL https://mise.run | sh" }, {
    env = { MISE_INSTALL_PATH = mise, MISE_QUIET = "1" },
  }):wait()
end

load_env()

local M = {}

function M.install(on_ready)
  local first_install = not vim.uv.fs_stat(mise_env.MISE_DATA_DIR)
  if first_install then
    vim.notify("mise: installing language servers and formatters")
  else
    on_ready()
  end

  run({ "install" }, vim.schedule_wrap(function(result)
    load_env()
    on_ready()

    if result.code ~= 0 then
      local failures = vim.tbl_filter(function(line)
        return line:find("✗") or line:find("ERROR")
      end, vim.split(result.stderr, "\n"))
      vim.notify("mise: install failed\n" .. table.concat(failures, "\n"), vim.log.levels.ERROR)
    elseif first_install then
      vim.notify("mise: language servers and formatters installed")
    end
  end))
end

return M
