#!/usr/bin/env bash
set -o pipefail

# Resolve the repository location before changing directories.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# If in the live environment, start the live installer from this repository.
if [ -d "/iso" ] || [ "$(findmnt -o FSTYPE -n /)" = "tmpfs" ]; then
  sudo bash "$SCRIPT_DIR/live-install.sh"
  exit 0
fi

# The normal installer stages the repository in a root-owned, persistent location.
if [[ $EUID -eq 0 && "${NIXOS_DOTFILES_ROOT:-0}" != "1" ]]; then
  echo "Run this script as a regular user, without sudo. Exiting..."
  exit 1
fi

# Check if using NixOS. If not using NixOS, script will exit.
if [[ ! "$(grep -i nixos </etc/os-release)" ]]; then
  echo "This installation script only works on NixOS! Download an iso at https://nixos.org/download/"
  echo "You can either use this script in the live environment or booted into a system."
  exit 1
fi

# Keep the Git checkout in ~/rice (user-owned); /etc/nixos is only a deployed copy.
INSTALL_USER="${SUDO_USER:-${USER}}"
USER_HOME="$(getent passwd "$INSTALL_USER" | cut -d: -f6)"
RICE_SOURCE="$USER_HOME/rice"
if [[ "$SCRIPT_DIR" != "$RICE_SOURCE" && ! -d "$RICE_SOURCE/.git" ]]; then
  mkdir -p "$RICE_SOURCE"
  tar -C "$SCRIPT_DIR" --exclude='./.git' -cf - . | tar -C "$RICE_SOURCE" -xf -
  if [[ -d "$SCRIPT_DIR/.git" ]]; then
    cp -a "$SCRIPT_DIR/.git" "$RICE_SOURCE/.git"
  fi
  chown -R "$INSTALL_USER:$(id -gn "$INSTALL_USER")" "$RICE_SOURCE"
fi

if [[ ! -d "$RICE_SOURCE/.git" ]]; then
  echo "A Git checkout is required at $RICE_SOURCE for rice-sync."
  exit 1
fi

if [[ "$SCRIPT_DIR" != "/etc/nixos" ]]; then
  [[ ! -L /etc/nixos ]] || sudo rm /etc/nixos
  sudo mkdir -p /etc/nixos
  sudo tar -C "$RICE_SOURCE" --exclude='./.git' -cf - . | sudo tar -C /etc/nixos -xf -
fi

if [[ $EUID -ne 0 ]]; then
  exec sudo env NIXOS_DOTFILES_ROOT=1 bash /etc/nixos/install.sh
fi

cd "$RICE_SOURCE"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

success() {
  echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}║                    NixOS Installation Successful!                     ║${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}║       Please reboot your system for the changes to take effect.       ║${NC}"
  echo -e "${GREEN}║                                                                       ║${NC}"
  echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════════════╝${NC}"
}

info() {
  echo -e "\n${GREEN}$1${NC}"
}

warn() {
  echo -e "${YELLOW}$1${NC}"
}

error() {
  echo -e "${RED}Error: $1${NC}" >&2
}

currentUser=$(logname)

# Install the game wallpaper collection into the user's Pictures directory.
user_home=$(getent passwd "$currentUser" | cut -d: -f6)
wallpaper_source="/etc/nixos/modules/themes/wallpapers/games"
if [[ -n "$user_home" && -d "$wallpaper_source" ]]; then
  wallpaper_destination="$user_home/Pictures/Wallpapers/Games"
  install -d -o "$currentUser" -g "$(id -gn "$currentUser")" "$wallpaper_destination"
  cp -a "$wallpaper_source/." "$wallpaper_destination/"
  chown -R "$currentUser:$(id -gn "$currentUser")" "$user_home/Pictures/Wallpapers"
  info "Game wallpapers copied to $wallpaper_destination"
else
  warn "Could not locate the user's home directory or the game wallpaper collection; skipping wallpaper copy."
fi

choose_drivers() {
  local host="$1"
  local driver_file driver_name driver_choice selected_driver
  local -a available_drivers=()

  # Discover drivers from the module/profile directory structure.
  for driver_file in ./modules/hardware/video/*.nix; do
    [ -f "$driver_file" ] || continue
    driver_name="$(basename "$driver_file" .nix)"
    if [ -f "./modules/hardware/video/profiles/$driver_name/variables.nix" ]; then
      available_drivers+=("$driver_name")
    fi
  done

  if [ "${#available_drivers[@]}" -eq 0 ]; then
    error "No complete GPU driver profiles found."
    return 1
  fi

  info "Choose a GPU driver profile:"
  for i in "${!available_drivers[@]}"; do
    printf '  %d) %s\n' "$((i + 1))" "${available_drivers[$i]}"
  done
  echo "Each driver uses its settings from modules/hardware/video/profiles/<driver>/variables.nix."

  while true; do
    read -r -p "Enter choice (1-${#available_drivers[@]}): " driver_choice
    if [[ "$driver_choice" =~ ^[0-9]+$ ]] &&
      [ "$driver_choice" -ge 1 ] &&
      [ "$driver_choice" -le "${#available_drivers[@]}" ]; then
      selected_driver="${available_drivers[$((driver_choice - 1))]}"
      break
    fi
    error "Invalid choice. Select a number from 1 to ${#available_drivers[@]}."
  done

  if ! grep -qE '^[[:space:]]*videoDriver[[:space:]]*=' "./hosts/$host/variables.nix"; then
    error "videoDriver is missing from ./hosts/$host/variables.nix."
    return 1
  fi

  sed -i -E "s|^[[:space:]]*videoDriver[[:space:]]*=.*;|  videoDriver = \"$selected_driver\"; # nvidia, amdgpu, intel, nvk|" "./hosts/$host/variables.nix"
  info "Selected GPU profile: $selected_driver"
  info "Driver settings: modules/hardware/video/profiles/$selected_driver/variables.nix"
}
open_variables() {
  local selected_host="$1"

  # Find available editor and open
  for editor in "${EDITOR}" nano vim vi; do
    if command -v "$editor" &>/dev/null; then
      $editor "./hosts/$selected_host/variables.nix"
      break
    fi
  done
}

list_hosts() {
  local hosts=()
  for host_dir in ./hosts/*/; do
    if [ -d "$host_dir" ]; then
      host_name=$(basename "$host_dir")
      hosts+=("$host_name")
    fi
  done
  printf '%s\n' "${hosts[@]}"
}

create_new_host() {
  local new_name="$1"
  local template="$2"

  if [ -z "$new_name" ]; then
    error "Host name cannot be empty"
    return 1
  fi

  if [ -d "./hosts/$new_name" ]; then
    error "Host '$new_name' already exists"
    return 1
  fi

  if [ ! -d "./hosts/$template" ]; then
    error "Template host '$template' does not exist"
    return 1
  fi

  info "Creating new host '$new_name' from template '$template'..."
  cp -r "./hosts/$template" "./hosts/$new_name" || {
    error "Failed to copy template"
    return 1
  }

  # Hardware is machine-specific. Never inherit it from the template host.
  rm -f "./hosts/$new_name/hardware-configuration.nix"

  # Update hostname in the new host's variables.nix if it exists
  if [ -f "./hosts/$new_name/variables.nix" ]; then
    sed -i -e "s/hostname = .*;/hostname = \"$new_name\";/" "./hosts/$new_name/variables.nix"
  fi

  echo "Host '$new_name' created successfully."
  return 0
}

add_host_to_flake() {
  local host_name="$1"

  info "Adding host '$host_name' to flake.nix..."

  # Check if host already exists in flake
  if grep -q "\"$host_name\"" flake.nix; then
    warn "Host '$host_name' already exists in flake.nix"
    return 0
  fi

  awk -v host="$host_name" '
    /nixosConfigurations = {/ {
      print
      getline
      print
      print "        " host " = mkHost \"" host "\";"
      next
    }
    { print }
  ' flake.nix >flake.nix.tmp && mv flake.nix.tmp flake.nix

  info "Host '$host_name' added to flake.nix"
  return 0
}

info "NixOS Configuration Host Selection"

available_hosts=($(list_hosts))

if [ ${#available_hosts[@]} -eq 0 ]; then
  error "No hosts found in hosts directory"
  exit 1
fi

echo -e "\nAvailable hosts:"
for i in "${!available_hosts[@]}"; do
  echo "  $((i + 1))) ${available_hosts[$i]}"
done
echo "  n) Create new host"

while true; do
  read -p "Select host to use [Default: 1]: " host_choice
  host_choice=${host_choice:-1}

  if [[ "$host_choice" == "n" ]] || [[ "$host_choice" == "N" ]]; then
    read -p "Enter name for new host: " new_host_name

    if [[ ! "$new_host_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
      error "Invalid host name. Use only letters, numbers, hyphens, and underscores."
      continue
    fi

    echo "Select template host:"
    for i in "${!available_hosts[@]}"; do
      echo "  $((i + 1))) ${available_hosts[$i]}"
    done

    read -p "Template choice [Default: 1]: " template_choice
    template_choice=${template_choice:-1}

    if [[ "$template_choice" =~ ^[0-9]+$ ]] && [ "$template_choice" -ge 1 ] && [ "$template_choice" -le ${#available_hosts[@]} ]; then
      template_host="${available_hosts[$((template_choice - 1))]}"

      if create_new_host "$new_host_name" "$template_host"; then
        selected_host="$new_host_name"
        add_host_to_flake "$selected_host"
        break
      fi
    else
      error "Invalid choice. Please try again."
    fi
  elif [[ "$host_choice" =~ ^[0-9]+$ ]] && [ "$host_choice" -ge 1 ] && [ "$host_choice" -le ${#available_hosts[@]} ]; then
    selected_host="${available_hosts[$((host_choice - 1))]}"
    break
  else
    error "Invalid choice. Please try again."
  fi
done

info "Using host: $selected_host"

choose_drivers "$selected_host" || exit 1

sed -i -e "s/username = .*;/username = \"$currentUser\";/" "./hosts/$selected_host/variables.nix"

read -p "Edit variables.nix for host: $selected_host? (Y/n): " edit_vars
if [[ ! "$edit_vars" =~ ^[nN]$ ]]; then
  open_variables "$selected_host"
fi

# Always detect hardware on this machine. Do not copy a possibly stale file from /etc/nixos.
info "Generating hardware configuration for host '$selected_host'..."
hardware_tmp="$(mktemp)"
if ! sudo nixos-generate-config --show-hardware-config | sudo tee "$hardware_tmp" >/dev/null; then
  sudo rm -f "$hardware_tmp"
  error "Failed to generate hardware configuration for this machine."
  exit 1
fi
sudo chown "$currentUser:$(id -gn "$currentUser")" "$hardware_tmp"
mv "$hardware_tmp" "./hosts/$selected_host/hardware-configuration.nix" || {
  error "Failed to install generated hardware configuration."
  exit 1
}

chown -R "$currentUser:$(id -gn "$currentUser")" "$RICE_SOURCE/hosts/$selected_host"
chown "$currentUser:$(id -gn "$currentUser")" "$RICE_SOURCE/flake.nix"

sudo rm -rf /etc/nixos/.git
RSYNC=(rsync)
if ! command -v rsync >/dev/null 2>&1; then
  RSYNC=(nix --extra-experimental-features 'nix-command flakes' run nixpkgs#rsync --)
fi
sudo mkdir -p /etc/nixos
sudo "${RSYNC[@]}" -a --delete --exclude='/.git' --exclude='/.git/**' \
 "$RICE_SOURCE/" /etc/nixos/

info "Building NixOS configuration for host: $selected_host"
printf '%s\n' "$selected_host" | sudo tee /etc/nixos/.rice-host >/dev/null
sudo install -Dm755 "$RICE_SOURCE/scripts/rice-sync" /usr/local/bin/rice-sync
sudo nixos-rebuild boot --flake "/etc/nixos#$selected_host"

if [ $? -eq 0 ]; then
  user_zshrc="$user_home/.zshrc"
  touch "$user_zshrc"
  grep -Fqx "alias sync='sudo rice-sync --sync'" "$user_zshrc" || printf "%s\\n" "alias sync='sudo rice-sync --sync'" >> "$user_zshrc"
  grep -Fqx "alias sync-github='sudo rice-sync --sync --github'" "$user_zshrc" || printf "%s\\n" "alias sync-github='sudo rice-sync --sync --github'" >> "$user_zshrc"
  chown "$currentUser:$(id -gn "$currentUser")" "$user_zshrc"
  echo
  info "Set a local password for $currentUser"
  if ! passwd "$currentUser"; then
    warn "Could not set the password. Run 'passwd' before rebooting."
  fi
  echo
  success
else
  error "NixOS rebuild failed."
  exit 1
fi
