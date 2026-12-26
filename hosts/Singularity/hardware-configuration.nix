# TEMPLATE ONLY: this file is replaced by nixos-generate-config on the target machine.
# Do not deploy this placeholder directly. It deliberately contains no machine UUIDs,
# encryption mappings, CPU-vendor settings, or machine-specific mount points.
{ lib, modulesPath, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "ahci"
    "usb_storage"
    "sd_mod"
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/NIXOS_ROOT";
    fsType = "auto";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
