{
  username = "nikituch";

  # Desktop Environment
  desktop = "hyprland"; # hyprland, i3, gnome, plasma6

  # Theme & Appearance
  theme = "catppuccin"; # gruvbox, catppuccin, dracula, rose-pine
  bar = "noctalia"; # waybar, noctalia, wayle
  waybarTheme = "minimal"; # stylish, minimal
  sddmTheme = "jake_the_dog"; # astronaut, black_hole, purple_leaves, jake_the_dog, hyprland_kath
  defaultWallpaper = "evening-sky.webp"; # Change with SUPER + SHIFT + W (Hyprland)
  hyprlockWallpaper = "kurzgesagt-galaxies.webp";

  # Default Applications
  terminal = "ghostty"; # wezterm, ghostty, kitty, alacritty
  editor = "nixvim"; # nixvim, zed, vscode, helix, doom-emacs, nvchad, neovim
  browser = "zen-beta"; # librewolf, zen-beta, firefox, floorp
  fileManager = "nemo"; # nemo, thunar, superfile, yazi, lf
  shell = "zsh"; # bash, zsh
  games = true; # Enable/Disable gaming module

  # Hardware
  hostname = "Singularity";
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
