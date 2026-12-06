#!/usr/bin/env bash
#
# Apply Rex.app settings that init.lua can't hold yet.
# init.lua is read by the Rex server; fonts and themes belong to the app, and
# rex.set only covers resume rules today. Re-running is safe.
#
# Preferred route is the app's own client.setting.* actions, which apply live
# but need Rex.app running with Remote Control on (Settings > General).
# Otherwise fall back to writing the app's preferences directly, which takes
# effect on the next launch. Those keys are undocumented and may change.

set -euo pipefail

FONT_NAME="FiraCode Nerd Font" # family from the font-fira-code-nerd-font cask
FONT_SIZE=14

if command -v rex >/dev/null 2>&1 &&
  rex "do" client.setting.terminal.typography.font value="$FONT_NAME" >/dev/null 2>&1; then
  rex "do" client.setting.terminal.typography.size value="$FONT_SIZE" >/dev/null
  echo "Applied Rex settings through the running app"
else
  defaults write com.superlogical.rex Workspace.terminalFontName -string "$FONT_NAME"
  defaults write com.superlogical.rex Workspace.terminalFontPointSize -int "$FONT_SIZE"
  echo "Wrote Rex preferences; restart Rex.app if it is running"
fi
