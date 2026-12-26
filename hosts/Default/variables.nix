{
  username = "nikituch";

  # Desktop Environment
  desktop = "hyprland"; # hyprland, i3, gnome, plasma6

  # Theme & Appearance
  theme = "gruvbox"; # gruvbox, catppuccin, dracula, rose-pine
  bar = "waybar"; # waybar, noctalia, wayle
  waybarTheme = "minimal"; # stylish, minimal
  sddmTheme = "jake_the_dog"; # astronaut, black_hole, purple_leaves, jake_the_dog, hyprland_kath
  defaultWallpaper = "evening-sky.webp"; # Change with SUPER + SHIFT + W (Hyprland)
  hyprlockWallpaper = "kurzgesagt-galaxies.webp";

  # Default Applications
  terminal = "kitty"; # Kitty is the only supported terminal
  editor = "nixvim"; # nixvim, zed, vscode, helix, doom-emacs, nvchad, neovim
  browser = "librewolf"; # librewolf, zen-beta, firefox, floorp
  fileManager = "nemo"; # nemo, thunar, superfile, yazi, lf
  shell = "zsh"; # bash, zsh
  games = false; # Enable/Disable gaming module

  # Hardware
  hostname = "nixos";
  videoDriver = "nvidia"; # nvidia, amdgpu, intel, nvk
  bluetoothSupport = false; # Whether your motherboard supports bluetooth
  batterySupport = false; # Whether device has a battery (laptop)

  # Localization
  timezone = "Europe/Prague";
  locale = "en_US.UTF-8";
  clock24h = true;
  kbdLayout = "us";
  kbdVariant = "";
  consoleKeymap = "us";
  capslockAsESC = false;
}
