{ pkgs, ... }:
{
  home-manager.sharedModules = [
    (_: {
      # Kitty is the sole terminal emulator used by every host.
      programs.kitty = {
        enable = true;
        package = pkgs.kitty;
        font = {
          size = 12.0;
          name = "monospace";
        };
        themeFile = "Catppuccin-Mocha";
        settings = {
          # shell = "${getExe pkgs.tmux}";

          cursor_trail = 3; # Fancy cursor movements
          cursor_trail_decay = "0.10 0.32"; # Animation speed
          # cursor_trail_decay = "0.10 0.4"; # Animation speed
          cursor_trail_start_threshold = "2";

          remember_window_size = "no"; # Bad on tiling window managers
          resize_in_steps = "yes";
          strip_trailing_spaces = "smart";
          macos_option_as_alt = "yes";
          macos_quit_when_last_window_closed = true;
          copy_on_select = "yes";
          confirm_os_window_close = 0;
          scrollback_lines = 10000;
          enable_audio_bell = false;
          mouse_hide_wait = 60;
          update_check_interval = 0;
          # placement_strategy = "top-left";

          ## Tabs
          tab_title_template = "{index}";
          active_tab_font_style = "normal";
          inactive_tab_font_style = "normal";
          tab_bar_style = "powerline";
          tab_powerline_style = "round";
          active_tab_foreground = "#1e1e2e";
          active_tab_background = "#cba6f7";
          inactive_tab_foreground = "#bac2de";
          inactive_tab_background = "#313244";
        };
        # shellIntegration.mode = "no-sudo";
        keybindings = {
          "ctrl+alt+n" = "launch --cwd=current";
          "alt+w" = "copy_and_clear_or_interrupt";
          "ctrl+y" = "paste_from_clipboard";
          "alt+1" = "goto_tab 1";
          "alt+2" = "goto_tab 2";
          "alt+3" = "goto_tab 3";
          "alt+4" = "goto_tab 4";
          "alt+5" = "goto_tab 5";
          "alt+6" = "goto_tab 6";
          "alt+7" = "goto_tab 7";
          "alt+8" = "goto_tab 8";
          "alt+9" = "goto_tab 9";
          "alt+0" = "goto_tab 10";

          # Tmux
          "ctrl+t" = "launch --cwd=current --type=overlay tmux-sessionizer";
          # "ctrl+t" = "launch --cwd=current --title tmux-sessionizer tmux-sessionizer";
          "ctrl+shift+left" = "no_op";
          "ctrl+shift+right" = "no_op";
        };
      };
    })
  ];
}
