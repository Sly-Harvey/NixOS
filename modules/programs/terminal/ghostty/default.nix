{ pkgs, ... }:
{
  home-manager.sharedModules = [
    (_: {
      programs.ghostty.enable = true;
      home.packages = [ pkgs.zellij ];
    })
  ];
}
