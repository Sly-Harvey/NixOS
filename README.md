# NixOS Dotfiles

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-Unstable-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS Unstable" />
  <img src="https://img.shields.io/badge/Home--Manager-enabled-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Home Manager" />
  <img src="https://img.shields.io/badge/Flakes-enabled-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white" alt="Nix Flakes" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-f5a97f?style=for-the-badge&logo=opensourceinitiative&logoColor=white" alt="MIT License" /></a>
</p>

A modular, flake-based NixOS configuration with Home Manager, built around Hyprland as its only desktop environment.

This repository is a personal fork of [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS). It is actively customised and should be treated as a personal configuration rather than a universal NixOS installer.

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

## Features

- Nix Flakes with the Nixpkgs unstable channel
- Home Manager user configuration
- Hyprland with Lua-based configuration and searchable shortcut help
- Waybar, Noctalia and Wayle bar choices for Hyprland
- Gruvbox, Catppuccin, Dracula and Rose Pine theme modules
- Per-host browser, terminal, editor, file manager and GPU-driver selection
- NVIDIA, AMDGPU and Intel graphics configurations
- GRUB for UEFI boot
- Terminal media clients: ytcli for YouTube and AniHub CLI for Ukrainian-dubbed anime
- Optional gaming, media, virtualisation and storage modules
- Development shell templates under `dev-shells/`
- Interactive installers for an existing NixOS system and the NixOS live ISO

## Repository structure

```text
.
├── .github/              # CI workflow and screenshots
├── dev-shells/           # Nix development shell templates
├── hosts/
│   ├── Default/          # Default host variables and hardware configuration
│   └── Singularity/      # Second host configuration
├── modules/
│   ├── core/             # Boot, users, networking, services and system settings
│   ├── desktop/          # Hyprland
│   ├── hardware/         # GPU and storage modules
│   ├── programs/         # Browsers, terminals, editors and applications
│   ├── scripts/          # System and desktop helper commands
│   └── themes/           # GTK/Qt theme modules and wallpapers
├── overlays/             # Nixpkgs overlays
├── pkgs/                 # Local package definitions
├── flake.nix
├── flake.lock
├── install.sh
└── live-install.sh
```

## Host profiles

The active host configuration is selected with `nixos-rebuild --flake .#<HOST>`.

| Setting | `Default` | `Singularity` |
| --- | --- | --- |
| Desktop | Hyprland | Hyprland |
| Theme | Gruvbox | Catppuccin |
| Bar | Waybar | Noctalia |
| Browser | LibreWolf | Zen Browser Beta |
| Terminal | Kitty | Kitty |
| Editor | Nixvim | Nixvim |
| File manager | Nemo | Nemo |
| GPU driver | NVIDIA | NVIDIA |
| Gaming module | Disabled | Enabled |

The host-specific choices live in `hosts/<HOST>/variables.nix`. Each host has a `hardware-configuration.nix` file. The tracked files are neutral placeholders only; the installer replaces the selected host's file with output from `nixos-generate-config` on the target machine. Never copy hardware configuration between machines or deploy a placeholder directly.

### Available selections

| Variable | Supported values |
| --- | --- |
| `theme` | `gruvbox`, `catppuccin`, `dracula`, `rose-pine` |
| `bar` (Hyprland) | `waybar`, `noctalia`, `wayle` |
| `terminal` | `kitty` (only supported terminal) |
| `editor` | `nixvim`, `neovim`, `nvchad`, `zed`, `vscode`, `helix`, `doom-emacs` |
| `browser` | `librewolf`, `zen-beta`, `firefox`, `floorp` |
| `fileManager` | `nemo`, `thunar`, `superfile`, `yazi`, `lf` |
| `shell` | `bash`, `zsh` |
| `videoDriver` | `nvidia`, `amdgpu`, `intel` |

Hyprland is the only supported desktop environment. Host profiles customise its theme, bar, applications and hardware settings.

## Requirements and hardware notes

- The flake currently defines `x86_64-linux` NixOS hosts.
- Nix with `nix-command` and `flakes` enabled is required.
- The boot configuration uses GRUB with EFI support. The tracked configurations expect a UEFI installation.
- The GPU driver selection must match the hardware. Do not copy a host's `hardware-configuration.nix` to another machine.
- Review disk, filesystem, encryption, boot and device settings before running either installer.
- `system.stateVersion` and Home Manager's `home.stateVersion` are release compatibility settings; do not change them just to match the current Nixpkgs channel.

## Installation

### From an existing NixOS installation

Clone the repository and run the installer as your regular user:

```bash
git clone https://github.com/nikitasadoviy-wq/NixOS-dotfiles.git
cd NixOS-dotfiles
./install.sh
```

The installer keeps the Git checkout in `~/rice` and deploys a copy to `/etc/nixos`. It asks you to select or create a host, choose a GPU driver, sets the host username, offers to edit `variables.nix`, and always generates fresh hardware configuration from the machine currently running the installer. It does not reuse `/etc/nixos/hardware-configuration.nix`, because that file may be stale or belong to another installation. It then runs a NixOS rebuild. After setup, ownership of `/nixos` is returned to the installed user so the flake can be edited and updated without running Git or Nix Flake commands as root. Read the prompts carefully before accepting changes.

### From the NixOS live ISO

Boot the NixOS live ISO, connect to the network, obtain this repository, then run:

```bash
sudo ./install.sh
```

The live installer asks you to choose a host, username, password, GPU driver, partitioning method and filesystem options. It generates hardware configuration from the mounted target system after partitioning and mounting, then installs that host. It can configure LUKS encryption.

> **Data-loss warning:** the live installer formats the EFI and root partitions you select. Manual partitioning can also format a selected home partition. Back up important files and verify every device and partition selection before continuing.

### Before applying a configuration manually

Inspect the target host's variables and hardware file, then evaluate the configuration:

```bash
nix flake metadata
nix eval --show-trace .#nixosConfigurations.Default.config.system.build.toplevel.drvPath
```

To build the system derivation without switching to it:

```bash
nix build .#nixosConfigurations.Default.config.system.build.toplevel
```

Replace `Default` with `Singularity` when checking the other host.

## SSH access

The OpenSSH service is configured for public-key authentication only:

- Root login is disabled.
- Password authentication is disabled.
- Keyboard-interactive authentication is disabled.
- A valid SSH public key is required.

Add your own public key to the target user's NixOS configuration. For example, inside the relevant `users.users.<name>` definition:

```nix
openssh.authorizedKeys.keys = [
  "ssh-ed25519 AAAA... your-device"
];
```

Only add the public key. Never put a private SSH key in this repository. Without an authorised public key, remote SSH login will not be available.

## Hyprland keybindings

The primary modifier is **Super** (the Windows key). The searchable shortcut window opens with `Super + ?`, `Super + /` or `Super + Ctrl + K`. The same helper is available from a terminal as `keybinds-show`.

| Shortcut | Action |
| --- | --- |
| `Super + Return`, `Super + T` | Open terminal |
| `Super + E` | Open selected file manager |
| `Super + C` | Open selected editor |
| `Super + F` | Open selected browser |
| `Super + D` | Rofi application launcher |
| `Super + Space` | Cycle keyboard layouts: host layout, Ukrainian, Russian |
| `Super + Alt + K` | Cycle keyboard layouts (alternate shortcut) |
| `Super + Shift + W` | Wallpaper picker |
| `Super + Z` | Emoji picker |
| `Super + Shift + T` | Tmux session picker |
| `Super + M` | Online music picker |
| `Super + U` | Rebuild the current NixOS host |
| `Super + ?`, `Super + /`, `Super + Ctrl + K` | Show keybinding help |
| `Super + Q` | Close focused window |
| `Alt + F4` | Force-kill focused window |
| `Super + W` | Toggle floating mode |
| `Super + Shift + G` | Toggle window group |
| `Alt + Return` | Toggle fullscreen |
| `Super + Alt + L` | Lock screen |
| `Super + Backspace` | Open session/power menu |
| `Super + Tab` | Cycle to the next window |
| `Super + arrows` or `Super + H/J/K/L` | Move focus |
| `Super + Shift + arrows` or `H/J/K/L` | Resize focused window |
| `Super + 1`–`0` | Switch to workspaces 1–10 |
| `Super + Shift + 1`–`0` | Move window to workspaces 1–10 |
| `Super + Ctrl + 1`–`0` | Move window without switching workspace |
| `Super + P` | Screenshot selected area |
| `Super + Ctrl + P` | Screenshot frozen screen |
| `Super + Print` | Screenshot focused monitor |
| `Super + Alt + P` | Screenshot all monitors |
| `Super + Shift + R` | Record selected area |
| `Super + Ctrl + R` | Record selected monitor |
| `XF86AudioPlay`, `XF86AudioPause` | Toggle media playback |
| `XF86AudioNext`, `XF86AudioPrev` | Change media track |
| `XF86AudioRaiseVolume`, `XF86AudioLowerVolume` | Adjust volume |
| `XF86MonBrightnessUp`, `XF86MonBrightnessDown` | Adjust brightness |

Some application shortcuts depend on optional packages enabled for the selected host. The full runtime list is the authoritative reference for the active Hyprland session.

## System and desktop commands

| Command | Description |
| --- | --- |
| `rebuild` | Regenerate the current host's hardware configuration and run `nixos-rebuild switch` using `/nixos`. |
| `list-gens` | List installed NixOS generations. |
| `rollback <N>` | Roll back to generation `N`. |
| `sysup` | Update flake inputs in `/nixos`, then run `rebuild`. |
| `update-input <name>` | Update the selected flake input. |
| `launcher drun` | Search installed applications. |
| `launcher window` | Switch between open windows. |
| `launcher file` | Browse files in Rofi. |
| `launcher wallpaper` | Search and set wallpapers. |
| `launcher emoji` | Search and insert emoji. |
| `launcher tmux` | Select a tmux session. |
| `launcher games` | Open the games launcher. |
| `keybinds-show` | Open the Hyprland shortcut reference. |
| `network` | Scan for Wi-Fi networks and connect interactively. |
| `driverinfo` | Print Vulkan device and driver information. |
| `tmux-sessionizer [directory]` | Open or switch to a tmux session for a project directory. |
| `ex <archive> [archive ...]` | Extract supported archive files. |
| `fnew <template> <directory>` | Create a project from a dev-shell template. |
| `finit <template>` | Initialise the current directory from a dev-shell template. |

The Bash and Zsh configurations also provide aliases such as `cls`, `l`, `ls`, `ll`, `tree`, `nv`, `vc`, `nf`, `ff`, `tp` and `tpr`. The `dots` alias changes to `/nixos`. A few directory shortcuts target personal paths under `/mnt` and may need editing on another machine.

## Rebuilding and rollback

After reviewing changes, use one of the following:

```bash
sudo nixos-rebuild switch --flake /nixos#Default
nh os switch --hostname Default
```

To list generations and roll back:

```bash
list-gens
rollback <GENERATION>
```

The Hyprland shortcut `Super + U` opens the configured rebuild helper.

## Development shells

Templates are stored in `dev-shells/`. List the available templates with:

```bash
nix flake show
```

Create a new project or initialise an existing directory:

```bash
nix flake new -t .#rust my-project
cd my-project
nix develop
```

```bash
nix flake init -t .#rust
nix develop
```

Replace `rust` with any template name shown by `nix flake show`. If the template uses direnv, run `direnv allow` in the project directory.

## Continuous integration

GitHub Actions currently checks:

1. Nix syntax for all tracked `.nix` files.
2. Bash syntax for shell scripts.
3. Flake metadata and lock-file validity.
4. Evaluation of the `Default` and `Singularity` NixOS system derivations.

The workflow evaluates configurations but does **not** perform full NixOS builds. Run a local `nix build` before deploying significant changes.

## Credits

- [Sly-Harvey/NixOS](https://github.com/Sly-Harvey/NixOS) — original configuration and scripts.
- [Hyprland](https://github.com/hyprwm/Hyprland) — Wayland compositor.
- [Rofi](https://github.com/davatorium/rofi) — application launcher.
- [NixOS](https://nixos.org/) and [Home Manager](https://github.com/nix-community/home-manager).

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.
