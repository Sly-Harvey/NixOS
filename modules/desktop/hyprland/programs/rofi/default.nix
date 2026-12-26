{
  pkgs,
  lib,
  host,
  ...
}:
let
  inherit (import ../../../../../hosts/${host}/variables.nix) theme;
in
{
  home-manager.sharedModules = [
    (_: {
      programs.rofi = {
        enable = true;
        settings = import ./config.nix { inherit lib pkgs; };
        plugins = with pkgs; [
          rofi-emoji
          rofi-games
        ];
      };
      xdg.configFile."rofi/launchers" = {
        source = ./launchers;
        recursive = true;
      };
      xdg.configFile."rofi/colors" = {
        source = ./colors;
        recursive = true;
      };
      xdg.configFile."rofi/theme/current.rasi".source = ./colors/${theme}.rasi;
    })
  ];
}
