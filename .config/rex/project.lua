-- Project actions
--   project_open: pick a ghq repository and switch to its session, creating it
--                 (with the dev layout) the first time
--   dev_layout:   open the dev layout in a new tab, in the focused pane's directory
-- Both take an optional dir= so they also run from the CLI without a prompt:
--   rex do project_open dir=~/ghq/github.com/owner/repo

local layouts = require("layouts")

local TERMINAL = "com.superlogical.terminal"

local function expand(path)
  return (path:gsub("^~", os.getenv("HOME")))
end

local function basename(path)
  return path:match("([^/]+)/*$")
end

-- The focused pane's directory. zsh doesn't report it (no OSC 7), so fall back
-- to the cwd of the pane's foreground process.
local function block_cwd(block_id)
  local p = rex.block.call(TERMINAL, "pwd", { block_id = block_id })
  if p and p.pwd then
    return (p.pwd:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end))
  end
  local proc = rex.block.call(TERMINAL, "process", { block_id = block_id })
  return proc and proc.foreground and proc.foreground.cwd
end

local function ghq(...)
  -- Actions run in the Rex server, which launchd starts with a bare PATH
  -- (/usr/bin:/bin:...), so Homebrew's bin has to be added for ghq.
  local path = "/opt/homebrew/bin:" .. (os.getenv("PATH") or "/usr/bin:/bin")
  local r, err = rex.exec({ "ghq", ... }, { env = { PATH = path } })
  if r == nil then error(err, 0) end
  if not r.ok then error(r.stderr, 0) end
  return r.stdout
end

local function pick_repo()
  local root = ghq("root"):gsub("\n$", "")
  local items = {}
  for rel in ghq("list"):gmatch("[^\n]+") do
    items[#items + 1] = {
      id = root .. "/" .. rel,
      title = basename(rel),
      subtitle = rel,
      icon = "folder",
    }
  end
  return rex.ui.pick({ title = "Open project", placeholder = "Filter repositories", items = items })
end

local function find_session(label)
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end
  for _, s in ipairs(list.sessions or {}) do
    if s.label == label then return s.session_id end
  end
end

-- Switching the app's view needs a client; from the CLI without Remote Control
-- there is none, which is fine: the session still exists.
local function show(session_id)
  pcall(rex.client.queue, "session.select", { session_id = session_id })
end

rex.action({
  name = "project_open",
  title = "Open Project…",
  description = "Switch to a ghq repository's session, creating it with the dev layout",
  category = "Project",
  keywords = "ghq repository repo workspace session",
  args = { dir = "string?" },
  run = function(ctx, args)
    local dir = args.dir and expand(args.dir) or pick_repo()
    if dir == nil then return end
    local label = basename(dir)

    local existing = find_session(label)
    if existing then
      show(existing)
      return { session_id = existing, created = false }
    end

    local created, err = rex.call("session.create", {
      label = label,
      initial_windows = { { window_label = label, layout = layouts.dev(dir) } },
    })
    if created == nil then error(err, 0) end
    show(created.session_id)
    return { session_id = created.session_id, created = true }
  end,
})

rex.action({
  name = "dev_layout",
  title = "Open Dev Layout",
  description = "Open the dev layout in a new tab, in the focused pane's directory",
  category = "Project",
  args = { dir = "string?" },
  run = function(ctx, args)
    local dir = args.dir and expand(args.dir) or block_cwd(ctx.block_id)
    if dir == nil then error("couldn't tell the focused pane's directory", 0) end
    local w, err = rex.session.new_window({ window_label = basename(dir), layout = layouts.dev(dir) })
    if w == nil then error(err, 0) end
    return { window_id = w.window_id }
  end,
})
