{ host, pkgs, ... }:
let
  vars = import ../../../../hosts/${host}/variables.nix;
  theme = vars.theme;
  terminal = "${pkgs.kitty}/bin/kitty";
in
{
  home-manager.sharedModules = [
    (_: {
      programs.superfile = {
        enable = true;
        firstUseCheck = false;
        settings = {
          theme = if theme == "gruvbox" then "gruvbox" else "catppuccin-mocha";
          nerdfont = true;
        };
      };

      xdg.desktopEntries.superfile = {
        name = "Superfile";
        genericName = "Terminal File Manager";
        exec = "${terminal} --class \"fileManager\" -e superfile %f";
        terminal = false;
        mimeType = [ "inode/directory" ];
        categories = [
          "System"
          "FileTools"
        ];
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = [ "superfile.desktop" ];
        };
      };
    })
  ];
}
