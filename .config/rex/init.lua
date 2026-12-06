-- Migrated from Ghostty (~/.config/ghostty/config)

-- cmd+k clears the terminal (user's choice); the session picker moves to shift+cmd+k
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

-- Project sessions (ghq) and the dev layout, see project.lua and layouts.lua
require("project")
rex.bind("alt+cmd+p", "project_open")
rex.bind("alt+cmd+l", "dev_layout")
