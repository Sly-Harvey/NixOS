{ host, pkgs, ... }:
{
  # these will be overlayed in nixpkgs automatically.
  # for example: environment.systemPackages = with pkgs; [pokego];
  pokego = pkgs.callPackage ./pokego.nix { };
  ytcli = pkgs.callPackage ./ytcli.nix { };
  anihub-cli = pkgs.callPackage ./anihub-cli.nix { };
}
