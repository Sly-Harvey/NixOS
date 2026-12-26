{
  host,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) getExe;
  inherit (import ../../../hosts/${host}/variables.nix)
    bar
    browser
    terminal
    editor
    fileManager
    kbdLayout
    kbdVariant
    capslockAsESC
    defaultWallpaper
    ;

  terminalOpenExec =
    if terminal == "wezterm" then "wezterm start --"
    else terminal;
  terminalCommandExec =
    if terminal == "wezterm" then "wezterm start --"
    else "${terminal} -e";
  terminalRebuildExec =
    if terminal == "wezterm" then "wezterm start --class rebuild -- rebuild"
    else if terminal == "ghostty" then "ghostty --class=com.mitchellh.ghostty.rebuild -e rebuild"
    else "${terminal} -e rebuild";
  terminalClassExec =
    if terminal == "wezterm" then "wezterm start --class"
    else "${terminal} --class";
  terminalExecFlag = if terminal == "wezterm" then "--" else "-e";

  editorCommand =
    if builtins.elem editor [ "nixvim" "neovim" "nvchad" ] then "nvim"
    else if editor == "zed" then "zeditor"
    else if editor == "vscode" then "code"
    else if editor == "helix" then "hx"
    else if editor == "doom-emacs" then "emacs"
    else "nano";

  # Import script modules
  # autowaybar = pkgs.callPackage ./scripts/autowaybar.nix { };
  autoclicker = pkgs.callPackage ./scripts/autoclicker.nix { };
  batterynotify = pkgs.callPackage ./scripts/batterynotify.nix { };
  clipmanager = pkgs.callPackage ./scripts/clipmanager.nix { };
  fileManagerScript = pkgs.callPackage ./scripts/file-manager.nix { inherit terminal; };
  gamemode = pkgs.callPackage ./scripts/gamemode.nix { };
  keyboardswitch = pkgs.callPackage ./scripts/keyboardswitch.nix { };
  keybinds-yad = pkgs.callPackage ./scripts/keybinds-yad.nix { inherit terminal browser editor fileManager; };
  # keybinds-rofi = pkgs.callPackage ./scripts/keybinds-rofi.nix { };
  # mediactrl = pkgs.callPackage ./scripts/mediactrl.nix { };
  launcher = pkgs.callPackage ../../scripts/launcher.nix { inherit lib pkgs terminal; };
  rofimusic = pkgs.callPackage ./scripts/rofimusic.nix { };
  screen-record = pkgs.callPackage ./scripts/screen-record.nix { };
  screenshot = pkgs.callPackage ./scripts/screenshot.nix { };
  wallpaper = pkgs.callPackage ./scripts/wallpaper.nix { inherit defaultWallpaper; };
  zoom = pkgs.callPackage ./scripts/zoom.nix { };
in
{
  home-manager.sharedModules = [
    (
      { config, ... }:
      {
        home.packages = [
          keybinds-yad
          keyboardswitch
        ];

        xdg.configFile."hypr/variables.lua" = {
          text = ''
            -- Scripts
            autoclicker = "${getExe autoclicker}"
            batterynotify = "${getExe batterynotify}"
            clipmanager = "${getExe clipmanager}"
            fileManagerScript = "${getExe fileManagerScript}"
            gamemode = "${getExe gamemode}"
            keyboardswitch = "${getExe keyboardswitch}"
            keybinds_yad = "${getExe keybinds-yad}"
            rofimusic = "${getExe rofimusic}"
            screen_record = "${getExe screen-record}"
            screenshot = "${getExe screenshot}"
            wallpaper = "${getExe wallpaper}"
            zoom = "${getExe zoom}"

            mainMod = "SUPER"
            launcher = "${getExe launcher}"
            bar = "${if bar == "wayle" then "wayle shell" else bar}"
            term = "${terminal}"
            termExec = "${terminalOpenExec}"
            termCommandExec = "${terminalCommandExec}"
            termRebuildExec = "${terminalRebuildExec}"
            editor = "${editorCommand}"
            browser = "${browser}"
            fileManager = "${fileManager}"
            capslockAsESC = ${lib.boolToString capslockAsESC}
            kbdLayout = "${kbdLayout}"
            kbdVariant = "${kbdVariant}"
          '';
        };
      }
    )
  ];
}
