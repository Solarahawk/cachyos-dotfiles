-- Hyprland default apps

TERMINAL     = "kitty"
FILE_MANAGER = "dolphin"
BROWSER      = "firefox"
EDITOR       = "gnome-text-editor --new-window"
CALCULATOR   = "gnome-calculator"

-- Monitors
MONITOR1 = ""
MONITOR2 = ""
MONITOR3 = ""
PRIMARY_MONITOR = MONITOR1

-- Workspaces
NUM_WPM = 3 -- Number of workspaces per monitor (Max 10)

-- Letter workspaces (Super+letter). H/J/K/L are left for focus.
-- Each letter is numeric workspace 100 + its alphabet position (A = 101 ... Z = 126),
-- named after the letter in workspaces.lua, so the bar sorts them alphabetically.
WORKSPACE_LETTERS = "ABCDEFGIMNOPQRSTUVWXYZ"
function letterWorkspace(letter)
    return 100 + letter:byte() - ("A"):byte() + 1
end
