{
  config,
  lib,
  pkgs,
  theme,
  font,
  ...
}:

{
  # Desktop bits that don't depend on the compositor: notifications, the
  # terminal, Wayland utilities. dwl itself lives in home/dwl/default.nix.

  # --- Notifications ---
  # Mod+n closes the newest one, Mod+Shift+n toggles do-not-disturb (bar
  # shows 󰂛 meanwhile): everything is hidden except critical notifications.
  services.mako = {
    enable = true;
    settings = {
      default-timeout = 5000;
      font = "${font.mono} 22px"; # pango: px, not pt, to stay on the 11 px grid
      # colors from Stylix (home/stylix.nix), but the border stays the
      # green accent instead of its blue and the progress bar a shade darker
      border-color = lib.mkForce "#${theme.green}";
      progress-color = lib.mkForce "over #${theme.bg2}";
      # sections are sorted by name, the second one comes later and wins
      "mode=do-not-disturb".invisible = 1;
      "mode=do-not-disturb urgency=critical".invisible = 0;
    };
  };

  # --- Terminal ---
  # ghostty kept as the single terminal; kitty/tabby/termius dropped
  # (duplicated terminal/SSH-client functionality).
  # Settings carried over from ~/.dotfiles/.config/ghostty/config. Colors
  # come from Stylix (home/stylix.nix): a "stylix" theme with the 16 ANSI
  # colors of theme/everforest.nix; the font is set here, in px.
  programs.ghostty = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      font-family = font.mono;
      font-size = 16.5; # pt at 96 dpi: 22 px, 2x Departure Mono's 11 px grid
      font-style = "Regular";

      window-padding-x = 12;
      window-padding-y = 12;
      window-decoration = true;
      confirm-close-surface = false;

      cursor-style = "block";
      cursor-style-blink = true;
      mouse-hide-while-typing = true;
      scrollback-limit = 10000;

      shell-integration = "detect";
      # ssh-env/ssh-terminfo: TERM stays xterm-ghostty (home/shell.nix no
      # longer forces xterm-256color), ssh installs its terminfo on the host
      # or falls back to xterm-256color there
      shell-integration-features = "cursor,sudo,title,ssh-env,ssh-terminfo";
      # No split keybinds: splits are tmux's job (home/tmux.nix), and
      # Alt+hjkl goes through to nvim, which resizes windows with it

      # Every new window or tab starts in a fresh tmux session; switching
      # between sessions is done from inside tmux. `ghostty -e <cmd>` (nmtui,
      # bluetui, fuzzel, the Mod+grave scratchpad) sets initial-command,
      # which wins over this, so those stay outside tmux.
      # destroy-unattached only for this throwaway session: it dies with the
      # window or once you switch away from it. Sessions made by hand
      # (`tmux new -s lab`) don't have it and outlive detach and switching.
      command = "${config.programs.tmux.package}/bin/tmux new-session \\; set-option destroy-unattached on";
    };
  };

  # The services below are WantedBy graphical-session.target, which
  # dwl-session.target (home/dwl/default.nix) pulls in at login.

  # --- Clipboard history ---
  # wl-paste in watch mode feeding cliphist, as a user service (plus one
  # for images); also puts cliphist itself in PATH for `cliphist list`.
  services.cliphist.enable = true;

  # --- Wallpaper ---
  # A random picture from ~/Pictures/Wallpapers, a new one every 5 minutes,
  # picked separately for each monitor, including ones plugged in later.
  # "center" zooms the picture to cover the screen and crops what sticks out,
  # without stretching. wpaperd doesn't fail without pictures: with an empty
  # directory it warns and watches it for new files; if the directory is
  # missing it logs an error and runs with no wallpaper (dwl's rootcolor
  # shows through) until `systemctl --user restart wpaperd`.
  services.wpaperd = {
    enable = true;
    settings.any = {
      path = "${config.home.homeDirectory}/Pictures/Wallpapers";
      duration = "2m";
      sorting = "random";
      mode = "center";
    };
  };

  # --- Monitors ---
  # dwl alone already places a new monitor (monrules in home/dwl/config.h);
  # kanshi puts the external one to the right of the laptop at scale 1.
  # "desk" is the HCS PXG27QV2 (matched by its description, so any connector)
  # at 144 Hz instead of its preferred 60; it must come before "external",
  # since kanshi takes the first matching profile and "*" matches anything.
  # Modes are in mHz as wlr-randr shows them: kanshi picks the closest mode
  # within 0.05 Hz, so 144.002 can only be 144.001999, never 120 or 60.
  # No adaptiveSync: HDMI-A-2 on the NVIDIA reports vrr_capable = 0, and
  # wlroots would then reject the whole profile (README.md in home/dwl).
  # "*" is any other output, whatever connector it is on (see `wlr-randr`).
  # dwlb puts a bar on a new output by itself, but its status text only
  # arrives with dwl-status's next line, so each profile asks for it at once.
  services.kanshi = {
    enable = true;
    settings = [
      {
        profile.name = "laptop";
        profile.exec = "dwl-status refresh";
        profile.outputs = [
          {
            criteria = "eDP-1";
            status = "enable";
            position = "0,0";
          }
        ];
      }
      {
        profile.name = "desk";
        profile.exec = "dwl-status refresh";
        profile.outputs = [
          {
            criteria = "eDP-1";
            status = "enable";
            mode = "1920x1200@165.015Hz";
            position = "0,0";
            scale = 1.0;
          }
          {
            criteria = "HCS PXG27QV2 0x00000001";
            status = "enable";
            mode = "2560x1440@144.002Hz";
            position = "1920,0";
            scale = 1.0;
          }
        ];
      }
      {
        profile.name = "external";
        profile.exec = "dwl-status refresh";
        profile.outputs = [
          {
            criteria = "eDP-1";
            status = "enable";
            position = "0,0";
          }
          {
            criteria = "*";
            status = "enable";
            position = "1920,0";
            scale = 1.0;
          }
        ];
      }
    ];
  };

  # --- Night light ---
  # Warmer screen from sunset to sunrise, computed for Tashkent
  # (time.timeZone in configuration.nix), fading over the twilight.
  services.wlsunset = {
    enable = true;
    latitude = 41.3;
    longitude = 69.3;
    temperature.night = 4000;
  };

  # --- Media players ---
  # playerctl (media keys in home/dwl/config.h) goes to whichever player was
  # active last (Spotify, mpv with mpv-mpris, Firefox), not the first one.
  services.playerctld.enable = true;

  # --- Screenshots, brightness, outputs ---
  # Wayland utilities called from home/dwl/config.h;
  # wlr-randr lists the outputs (names, modes, scale) for the kanshi profiles.
  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    brightnessctl
    wlr-randr
    playerctl
  ];
}
