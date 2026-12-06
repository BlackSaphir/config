#!/usr/bin/env bash
# macOS settings from github.com/BlackSaphir/config. Safe to run again.
#
#   bash macos/defaults.sh
#
# Screenshot shortcuts:
#   Cmd+Shift+4  copies the selected area to the clipboard (instead of saving
#                a file to the desktop; that shortcut is turned off)
# Check the result in System Settings > Keyboard > Keyboard Shortcuts >
# Screenshots.
#
# Dock:
#   No "suggested and recent apps" section: only pinned and running apps
set -euo pipefail

if [ "$(uname -s)" != Darwin ]; then
    echo 'This script is for macOS only.' >&2
    exit 1
fi

# One entry in System Settings > Keyboard > Keyboard Shortcuts.
#   $1 id, $2 enabled (true/false), $3 character code, $4 key code, $5 modifiers
# Modifiers add up: Shift 131072, Control 262144, Option 524288, Command 1048576.
hotkey() {
    defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" \
        "<dict><key>enabled</key><$2/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$3</integer><integer>$4</integer><integer>$5</integer></array></dict></dict>"
}

CMD_SHIFT=1179648

# 30: save picture of selected area as a file: off
hotkey 30 false 52 21 "$CMD_SHIFT"
# 31: copy picture of selected area to the clipboard: Cmd+Shift+4 ('4' = 52, key code 21)
hotkey 31 true 52 21 "$CMD_SHIFT"

# Dock: hide the suggested and recent apps section.
defaults write com.apple.dock show-recents -bool false
killall Dock 2>/dev/null || true

# Apply without logging out. If this tool is missing, log out and back in.
activate=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
if [ -x "$activate" ]; then
    "$activate" -u
    echo 'Done. Cmd+Shift+4 now copies the selected area to the clipboard.'
else
    echo 'Done. Log out and back in to apply the new shortcuts.'
fi
