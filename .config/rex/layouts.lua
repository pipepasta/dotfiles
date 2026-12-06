-- Window layouts used by project.lua's actions.
local M = {}

local SHELL = "com.superlogical.terminal.shell"

-- A terminal in dir. Pass a command line as `run` to type it at the shell's
-- prompt: the shell stays when the program exits, so it can be started again.
-- (options.command would run the program instead of a shell, and the pane
-- closes when it exits.)
local function term(dir, run)
  local options = { cwd = dir }
  if run then options.initial_input = run .. "\n" end
  return rex.layout.block({ flavor = SHELL, options = options })
end

-- The dev layout for a project directory.
--   rex.layout.horizontal(ratio, left, right)  side by side, ratio = left's share
--   rex.layout.vertical(ratio, top, bottom)    stacked, ratio = top's share
-- Splits nest, e.g. horizontal(0.6, a, vertical(0.5, b, c)).
function M.dev(dir)
  -- claude on the left, two shells stacked on the right
  return rex.layout.horizontal(0.6,
    term(dir, "claude"),
    rex.layout.vertical(0.5, term(dir), term(dir)))
end

return M
