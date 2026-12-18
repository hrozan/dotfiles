#!/usr/bin/env bash
# Apply the kitty.conf appearance to the Rex Mac app.
#
# Rex 1.0.1 keeps font, theme, padding and cursor in the app, not in init.lua,
# so they are set through client.setting.* actions instead. Requires
# Settings > General > Remote Control to be ON, or every call is refused.
#
# Usage: ./apply-appearance.sh [client-label]
set -euo pipefail

REX="${REX:-/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex}"
# Pick the live app client by ID, not by label: the CLIENT column can contain
# spaces ("Rex 1.0.1") so a fixed column number is wrong, and a label survives a
# restart on the stale entry too ("connection lost"), which makes it ambiguous.
CLIENT="${1:-$("$REX" client ls \
  | awk '!/connection lost/ {for (i=1; i<=NF; i++) if ($i=="app") {print $NF; exit}}')}"
[ -n "$CLIENT" ] || { echo "no Rex app client found; is Rex running?" >&2; exit 1; }

say() { printf '  %-34s' "$1"; }
set_it() { say "$1"; shift; "$REX" -C "$CLIENT" do "$@" >/dev/null && echo ok; }

echo "Applying kitty appearance to Rex client '$CLIENT':"

# Theme: Moonfly, imported from the Ghostty-format palette next to this script.
# Every import creates a NEW custom theme ("Imported Theme", then "Imported
# Theme 2", ...) and there is no action to delete one, so import only when the
# first one is missing; otherwise repeat runs pile up copies.
THEME_NAME="Imported Theme"
say "theme (import)"
# customThemes is stored as Data holding JSON, so `defaults read` prints a hex
# blob; decode the plist properly instead of grepping that output.
if python3 - "$THEME_NAME" <<'PY' 2>/dev/null; then
import getpass, json, plistlib, sys
path = f"/Users/{getpass.getuser()}/Library/Preferences/com.superlogical.rex.plist"
raw = plistlib.load(open(path, "rb")).get("Workspace.customThemes")
raw = raw.decode() if isinstance(raw, bytes) else raw
sys.exit(0 if any(t.get("name") == sys.argv[1] for t in json.loads(raw or "[]")) else 1)
PY
  echo "already imported"
else
  "$REX" -C "$CLIENT" do client.theme.import path="$HOME/.config/rex/themes/moonfly.conf" >/dev/null && echo ok
fi

# client.theme.import names every imported theme "Imported Theme" (the `name =`
# key in the .conf is ignored), so that, not "moonfly", is the value the theme
# settings take.
set_it "dark theme"      client.setting.themes.dark.palette value="Imported Theme"

# kitty has one theme, but Rex's light slot only accepts a *light* theme and
# Moonfly is dark, so it cannot be pinned there. Pinning the whole appearance to
# dark instead means a system light/dark switch never reaches the light slot.
set_it "appearance"      client.setting.interface.appearance.scheme value=dark

# Fonts: kitty pins Cascadia Code NF per style; Rex takes one family and
# synthesizes nothing, so the family plus ligatures covers all eight lines.
set_it "font family"     client.setting.terminal.typography.font value="Cascadia Code NF"
set_it "font size"       client.setting.terminal.typography.size value=13
set_it "ligatures (calt)" client.setting.terminal.advanced_fonts.ligatures value=true
set_it "bold/italic"     client.setting.terminal.advanced_fonts.bold_italic value=both

# Selection: these take a choice, not a color. kitty's selection_background
# #b2ceee / selection_foreground #080808 are carried by the imported theme's
# selection-background / selection-foreground keys, so "theme" uses them.
set_it "selection background" client.setting.terminal.selection.background value=theme
set_it "selection foreground" client.setting.terminal.selection.foreground value=theme

# Cursor: kitty's default block, no blink setting means kitty's own default on.
set_it "cursor style"    client.setting.terminal.cursor.style value=block

# Padding: kitty's tab_bar_margin_height 8.0 8.0 is the nearest analogue.
set_it "padding x"       client.setting.interface.pane_padding.horizontal value=8
set_it "padding y"       client.setting.interface.pane_padding.vertical   value=8

# Active pane edge, standing in for kitty's active_border_color #80a0ff. Rex
# takes a palette name here rather than a hex value; #80a0ff is Moonfly's color4,
# so "blue" resolves to the same color through the imported theme.
set_it "active pane edge"  client.setting.interface.active_panes.active_border value=true
set_it "active edge color" client.setting.interface.active_panes.active_border_color value=blue

echo "Done. Not settable in Rex 1.0.1, so deliberately dropped: kitty's powerline"
echo "tab bar styling, tab_title_template, macos_titlebar_color, cmd+shift+e picker."
