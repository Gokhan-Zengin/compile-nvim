local M = {}

local defaults = {
  focus = false,
  open_cmd = "botright copen",
  efm = nil,
}

local config = vim.deepcopy(defaults)
local last_cmd = ""

local function show_results(cmd, lines, code)
  local what = { title = cmd, lines = lines }
  if config.efm then
    what.efm = config.efm
  end
  vim.fn.setqflist({}, " ", what)

  if code ~= 0 or #lines > 0 then
    local prev = vim.api.nvim_get_current_win()
    vim.cmd(config.open_cmd)
    if not config.focus and vim.api.nvim_win_is_valid(prev) then
      vim.api.nvim_set_current_win(prev)
    end
  else
    vim.cmd("cclose")
  end

  if code ~= 0 then
    vim.notify(("Command failed (exit %d): %s"):format(code, cmd), vim.log.levels.ERROR)
  else
    vim.notify("Command succeeded: " .. cmd, vim.log.levels.INFO)
  end
end

function M.run(cmd)
  if not cmd or cmd == "" then
    return
  end
  last_cmd = cmd

  local chunks = {}
  local function collect(_, data)
    if data then
      chunks[#chunks + 1] = data
    end
  end

  vim.notify("Running: " .. cmd, vim.log.levels.INFO)

  vim.system(
    { vim.o.shell, vim.o.shellcmdflag, cmd },
    { text = true, stdout = collect, stderr = collect },
    function(res)
      vim.schedule(function()
        local output = table.concat(chunks):gsub("\r", "")
        local lines = vim.split(output, "\n", { trimempty = true })
        show_results(cmd, lines, res.code)
      end)
    end
  )
end

function M.prompt()
  vim.ui.input({
    prompt = "Compile command: ",
    default = last_cmd,
    completion = "shellcmd",
  }, M.run)
end

function M.rerun()
  if last_cmd == "" then
    return M.prompt()
  end
  M.run(last_cmd)
end

function M.setup(opts)
  if vim.fn.has("nvim-0.10") == 0 then
    vim.notify("compile.nvim requires Neovim >= 0.10", vim.log.levels.ERROR)
    return
  end

  config = vim.tbl_deep_extend("force", defaults, opts or {})

  vim.api.nvim_create_user_command("Compile", function(args)
    if args.args ~= "" then
      M.run(args.args)
    else
      M.prompt()
    end
  end, {
    nargs = "*",
    complete = "shellcmd",
    desc = "Run a command and show its output in the quickfix list",
  })

  vim.api.nvim_create_user_command("Recompile", M.rerun, {
    desc = "Re-run the last compile command",
  })
end

return M
