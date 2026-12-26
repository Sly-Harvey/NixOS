# NixOS Dotfiles

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS unstable" />
  <img src="https://img.shields.io/badge/Flakes-enabled-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Nix Flakes" />
  <img src="https://img.shields.io/badge/Home--Manager-integrated-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Home Manager" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-f5a97f?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" /></a>
</p>

A modular NixOS rice built with Nix Flakes and Home Manager. The desktop is based on **Hyprland**, with host-specific themes, panels, applications and hardware profiles.

This repository is a personal fork of [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS), substantially adapted for this setup. It is a configuration repository, not a standalone operating system or a universal one-click installer. Review the host settings and installation scripts before using it on another machine.

## Screenshots

<p align="center">
  <img src=".github/assets/preview1.png" alt="Desktop preview" width="100%" />
</p>
<p align="center">
  <img src=".github/assets/preview2.png" alt="Desktop preview" width="100%" />
</p>

<details>
<summary>More desktop previews</summary>
<p align="center">
  <img src=".github/assets/preview3.png" alt="Desktop preview" width="100%" />
  <img src=".github/assets/preview4.png" alt="Desktop preview" width="100%" />
  <img src=".github/assets/preview5.png" alt="Desktop preview" width="100%" />
</p>
</details>

## What's included

- **NixOS unstable** managed through Flakes, with Home Manager integrated into each host.
- **Hyprland only** as the supported Wayland compositor/window manager.
- **Limine** as the UEFI bootloader, with the boot menu configured to retain up to 10 NixOS generations.
- **Kitty** as the only supported terminal.
- **Nixvim** as the configured Neovim distribution/editor.
- Host-selectable themes, panels, browsers, file managers and GPU driver profiles.
- Core system modules for networking, audio/desktop integration, fonts, printing, security, services, Flatpak and common runtime support.
- **nix-ld** with a curated set of common runtime libraries for running many prebuilt Linux binaries outside the Nix store.
- Optional gaming stack: Steam, Proton-GE, ProtonUp-Qt, Lutris, Heroic, Cordial, Ryubing, Wine and Gamescope, plus MangoHud.
- Development shell templates in `dev-shells/`.
- Interactive installation scripts for an existing NixOS installation and the NixOS live environment.
- GitHub Actions checks for Nix and shell syntax, flake metadata and host evaluation.

## Desktop and host profiles

Both tracked profiles use Hyprland, Kitty, Nixvim and Nemo. Their current defaults are:

| Setting | `Default` | `Singularity` |
| --- | --- | --- |
| Theme | Gruvbox | Catppuccin |
| Panel | Waybar | Noctalia |
| Browser | LibreWolf | Zen Browser Beta |
| Terminal | Kitty | Kitty |
| Editor | Nixvim | Nixvim |
| File manager | Nemo | Nemo |
| GPU profile | Optional | Optional |
| Gaming module | Disabled | Enabled |
| Bluetooth | Disabled | Enabled |
| Battery support | Disabled | Optional |

Host-specific values are stored in `hosts/<HOST>/variables.nix`. The available theme modules are Gruvbox, Catppuccin, Dracula and Rose Pine. The panel choices are Waybar, Noctalia and Wayle. Hyprland remains the only supported desktop; these options customise the same desktop rather than selecting another DE/WM.

The GPU profile is selected per host from `modules/hardware/video/`. Available profiles should be checked in that directory before changing `videoDriver`; the selected profile must match the target hardware.

## Repository layout

```text
.
├── .github/              # CI workflows and preview images
├── dev-shells/           # Reusable Nix development shell templates
├── hosts/
│   ├── Default/          # Host variables and generated hardware config
│   └── Singularity/      # Host variables and generated hardware config
├── modules/
│   ├── core/             # Boot, system, users, networking and services
│   ├── desktop/hyprland/ # Hyprland configuration and desktop programs
│   ├── hardware/         # GPU and storage profiles
│   ├── programs/         # Applications and CLI tools
│   ├── scripts/          # Helper commands
│   └── themes/           # Themes and wallpapers
├── overlays/             # Nixpkgs overlays
├── pkgs/                 # Local package definitions
├── flake.nix
├── flake.lock
├── install.sh
└── live-install.sh
```

## Before installing

The flake currently defines the `Default` and `Singularity` NixOS configurations for **x86_64-linux**. The `aarch64-linux` entry in the formatter's supported systems does not mean that an ARM NixOS host is configured.

Before deploying this rice to a machine:

1. Read `hosts/<HOST>/variables.nix` and select the correct hostname, username, locale, timezone, GPU, Bluetooth and battery settings.
2. Generate a fresh `hardware-configuration.nix` on the target machine. Never reuse another computer's generated hardware configuration.
3. Review the boot, disk, filesystem, encryption and installer settings. The boot module uses **Limine with UEFI**; it does not configure GRUB or systemd-boot.
4. Understand what the installer will format or overwrite. Back up important data first.

The tracked hardware configuration files are placeholders intended to be replaced by the installer or by a fresh `nixos-generate-config` run. Do not deploy a placeholder as real hardware configuration.

## Installation

### From an existing NixOS system

Clone the repository and run the installer as a regular user:

```bash
git clone https://github.com/nikitasadoviy-wq/NixOS-dotfiles.git
cd NixOS-dotfiles
./install.sh
```

The existing-system installer stages the working Git checkout in `~/rice` and deploys the configuration to `/etc/nixos`. It guides you through host selection/creation, GPU profile selection and host settings, generates hardware configuration for the current machine, and runs a NixOS rebuild. Read each prompt and inspect the scripts before accepting changes.

### From the NixOS live ISO

Boot the official NixOS live ISO, connect to the network, obtain the repository and run:

```bash
git clone https://github.com/nikitasadoviy-wq/NixOS-dotfiles.git
cd NixOS-dotfiles
sudo ./install.sh
```

When launched in the live environment, `install.sh` hands off to `live-install.sh`. The live installer guides you through host, user, GPU and disk/filesystem setup, then generates hardware configuration from the mounted target system.

> **Data-loss warning:** the live installer partitions and formats the devices and partitions selected during setup. Manual partitioning may also format a selected home partition. Verify every disk and partition carefully and keep a backup.

## Evaluate and build a host

Inspect the configuration before switching:

```bash
nix flake metadata
nix eval --show-trace .#nixosConfigurations.Default.config.system.build.toplevel.drvPath
```

Build without activating:

```bash
nix build .#nixosConfigurations.Default.config.system.build.toplevel
```

Switch to a host configuration:

```bash
sudo nixos-rebuild switch --flake .#Default
```

Use `Singularity` instead of `Default` for the other profile. After installation, the repository's helper scripts and aliases may use the deployed configuration path under `/etc/nixos`; check the relevant script before adapting that workflow.

## Boot and recovery

The shared boot module configures:

- Limine with UEFI support.
- EFI system partition mounted at `/boot`.
- A 5-second boot menu timeout.
- Up to 10 NixOS generations in the Limine menu.
- Limine's interactive editor disabled.

GRUB and systemd-boot are not the configured bootloaders in this rice. NixOS generations can also be inspected and rolled back with the standard NixOS generation tools.

## Gaming profile

Gaming is enabled per host through `games = true` in `hosts/<HOST>/variables.nix`. The module currently provides Steam with Proton-GE compatibility, ProtonUp-Qt, Lutris, Heroic, Cordial, Ryubing, Wine staging, Gamescope and MangoHud. Some packages or services may require additional setup or may have hardware-specific limitations.

The gaming module is optional; the `Default` profile currently has it disabled, while `Singularity` has it enabled.

## Development shells

Templates live in `dev-shells/`. List the available templates with:

```bash
nix flake show
```

Create a project from a template:

```bash
nix flake new -t .#rust my-project
cd my-project
nix develop
```

Or initialise the current directory:

```bash
nix flake init -t .#rust
nix develop
```

Replace `rust` with a template name exposed by `nix flake show`. If a template uses direnv, run `direnv allow` in the project directory.

## Continuous integration

The GitHub Actions workflow checks:

1. Nix syntax for tracked `.nix` files.
2. Bash syntax for shell scripts.
3. Flake metadata and lock-file validity.
4. Evaluation of the `Default` and `Singularity` NixOS configurations.

CI evaluates the system derivations; it does **not** perform full NixOS builds or test installation on physical hardware. Run a local build and review the resulting changes before deploying.

## Credits

- [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) — upstream configuration and scripts this repository was forked from.
- [Hyprland](https://github.com/hyprwm/Hyprland) — Wayland compositor.
- [Limine](https://github.com/limine-bootloader/limine) — bootloader.
- [NixOS](https://nixos.org/) and [Home Manager](https://github.com/nix-community/home-manager).

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.
