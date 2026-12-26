{ pkgs, terminal, browser, editor, fileManager, ... }:
pkgs.writeShellScriptBin "keybinds-show" ''
  if ${pkgs.procps}/bin/pidof yad >/dev/null 2>&1; then
    ${pkgs.procps}/bin/pkill yad || true
    exit 0
  fi

  exec ${pkgs.yad}/bin/yad \
    --center \
    --title="Hyprland Keybindings" \
    --list \
    --width=980 \
    --height=840 \
    --search-column=2 \
    --column="Shortcut" \
    --column="Action" \
    --column="Command" \
    --button="Close:0" \
    "SUPER + Return" "Open terminal" "${terminal}" \
    "SUPER + T" "Open terminal" "${terminal}" \
    "SUPER + E" "Open file manager" "${fileManager}" \
    "SUPER + C" "Open configured editor" "${editor}" \
    "SUPER + F" "Open browser" "${browser}" \
    "SUPER + A" "Open application launcher" "launcher drun" \
    "SUPER + SPACE" "Cycle keyboard layout (primary, Ukrainian, Russian)" "keyboardswitch" \
    "SUPER + ALT + K" "Cycle keyboard layout" "keyboardswitch" \
    "SUPER + ?" "Show this keybinding list" "keybinds-show" \
    "SUPER + /" "Show this keybinding list" "keybinds-show" \
    "SUPER + CTRL + K" "Show this keybinding list" "keybinds-show" \
    "SUPER + SHIFT + W" "Choose wallpaper" "launcher wallpaper" \
    "SUPER + Z" "Open emoji picker" "launcher emoji" \
    "SUPER + SHIFT + T" "Choose Zellij session" "launcher zellij" \
    "SUPER + G" "Open games launcher (when gaming is enabled)" "launcher games" \
    "SUPER + M" "Open music launcher" "rofimusic" \
    "SUPER + SHIFT + S" "Launch Spotify (if installed)" "spotify" \
    "SUPER + SHIFT + Y" "Launch YouTube Music (if installed)" "youtube-music" \
    "CTRL + ALT + DELETE" "Open system monitor" "btop in terminal" \
    "CTRL + ALT + M" "Show system fetch" "microfetch in terminal" \
    "SUPER + U" "Rebuild this NixOS host" "rebuild" \
    "SUPER + Q" "Close focused window" "close" \
    "ALT + F4" "Force-kill focused window" "kill" \
    "SUPER + W" "Toggle floating window" "toggle floating" \
    "SUPER + SHIFT + G" "Toggle window group" "toggle group" \
    "ALT + Return" "Toggle fullscreen" "fullscreen" \
    "SUPER + TAB" "Cycle to next window" "cycle next" \
    "SUPER + ALT + L" "Lock screen" "Noctalia session lock / hyprlock" \
    "SUPER + BACKSPACE" "Open session and power menu" "Noctalia session panel / wlogout" \
    "SUPER + DELETE" "Open Hyprland shutdown UI" "hyprshutdown" \
    "CTRL + ESCAPE" "Toggle selected bar" "restart or stop bar" \
    "SUPER + F8" "Toggle autoclicker" "autoclicker --cps 40" \
    "SUPER + F9" "Enable warm night mode" "hyprsunset --temperature 2500" \
    "SUPER + F10" "Disable warm night mode" "pkill hyprsunset" \
    "SUPER + ALT + G" "Toggle game mode" "gamemode" \
    "SUPER + V" "Open clipboard manager" "clipmanager" \
    "SUPER + CTRL + C" "Pick a screen colour" "hyprpicker --autocopy --format=hex" \
    "SUPER + SHIFT + A" "Open audio controls" "Noctalia audio panel / pavucontrol" \
    "SUPER + SHIFT + M" "Open media controls" "Noctalia panel / online music fallback" \
    "SUPER + SHIFT + N" "Toggle notifications" "SwayNC / Noctalia notifications" \
    "SUPER + SHIFT + Q" "Toggle notifications" "SwayNC / Noctalia notifications" \
    "SUPER + P" "Screenshot selected area" "screenshot s" \
    "SUPER + CTRL + P" "Screenshot frozen screen" "screenshot sf" \
    "SUPER + PRINT" "Screenshot focused monitor" "screenshot m" \
    "SUPER + ALT + P" "Screenshot all monitors" "screenshot p" \
    "SUPER + SHIFT + R" "Record selected area" "screen-record a" \
    "SUPER + CTRL + R" "Record selected monitor" "screen-record m" \
    "XF86MonBrightnessDown" "Decrease brightness" "brightnessctl set 2%-" \
    "XF86MonBrightnessUp" "Increase brightness" "brightnessctl set +2%" \
    "XF86AudioLowerVolume" "Decrease volume" "pamixer -d 2" \
    "XF86AudioRaiseVolume" "Increase volume" "pamixer -i 2" \
    "XF86AudioMute" "Toggle audio mute" "pamixer -t" \
    "XF86AudioMicMute" "Toggle microphone mute" "pamixer --default-source -t" \
    "XF86AudioPlay / Pause" "Toggle playback" "playerctl play-pause" \
    "XF86AudioNext" "Next media track" "playerctl next" \
    "XF86AudioPrev" "Previous media track" "playerctl previous" \
    "SUPER + arrows / HJKL" "Move focus between windows" "focus direction" \
    "SUPER + SHIFT + arrows / HJKL" "Resize focused window" "resize window" \
    "SUPER + CTRL + arrows" "Switch relative workspace / first empty" "workspace r+1 / r-1 / empty" \
    "SUPER + SHIFT + CTRL + arrows / HJKL" "Move focused window inside layout" "move window direction" \
    "SUPER + CTRL + ALT + LEFT / RIGHT" "Move window to relative workspace" "move workspace r-1 / r+1" \
    "SUPER + PERIOD / COMMA" "Move window between scrolling columns" "layoutmsg move +col / -col" \
    "SUPER + 1-0" "Switch to workspace 1-10" "workspace 1-10" \
    "SUPER + SHIFT + 1-0" "Move window to workspace 1-10" "move to workspace 1-10" \
    "SUPER + CTRL + 1-0" "Move window silently to workspace 1-10" "move to workspace without following" \
    "SUPER + S" "Toggle special workspace" "toggle special workspace" \
    "SUPER + CTRL + S" "Move window to special workspace" "move to special workspace" \
    "SUPER + ALT + S" "Move window to special workspace" "move to special workspace" \
    "SUPER + LEFT CLICK" "Move window with mouse" "drag window" \
    "SUPER + RIGHT CLICK" "Resize window with mouse" "resize window" \
    "SUPER + CTRL + MOUSE WHEEL" "Zoom in or out" "zoom in / zoom out"
''
