{
  config,
  lib,
  pkgs,
  font,
  ...
}:

let
  # LearnHarness: not in nixpkgs, wrap the upstream AppImage in an FHS env.
  # Built-in updater can't write to the store: bump version + hash by hand.
  learnharness =
    let
      pname = "learnharness";
      version = "0.7.0";
      src = pkgs.fetchurl {
        url = "https://github.com/amosblomqvist/learnharness/releases/download/v${version}/LearnHarness-${version}-x86_64.AppImage";
        hash = "sha256-dyteBNOAy+inKnXb/yaa62pH9NRFJxGx2oBZqHIGdhM=";
      };
      contents = pkgs.appimageTools.extract { inherit pname version src; };
    in
    pkgs.appimageTools.wrapType2 {
      inherit pname version src;
      # .desktop + icon from the AppImage, so it shows up in the launcher
      extraInstallCommands = ''
        install -Dm444 ${contents}/learnharness.desktop $out/share/applications/learnharness.desktop
        substituteInPlace $out/share/applications/learnharness.desktop \
          --replace-fail 'Exec=AppRun' 'Exec=learnharness'
        cp -r ${contents}/usr/share/icons $out/share/
      '';
    };
in
{
  # mpv-mpris: playerctl (media keys in home/dwl/config.h) controls mpv too
  programs.mpv = {
    enable = true;
    scripts = [ pkgs.mpvScripts.mpris ];
  };

  # --- Screenshot annotation (Mod+Ctrl+s in home/dwl/config.h) ---
  # grim's area comes in on stdin; Enter copies the result and closes,
  # Ctrl+s saves it into ~/Pictures/Screenshots and closes.
  programs.satty = {
    enable = true;
    settings = {
      general = {
        app-id = "com.gabm.satty"; # floating rule in home/dwl/config.h
        early-exit = [
          "copy"
          "save"
        ];
        copy-command = "wl-copy";
        actions-on-enter = [ "save-to-clipboard" ];
        output-filename = "${config.home.homeDirectory}/Pictures/Screenshots/%Y-%m-%d_%H-%M-%S.png";
        initial-tool = "arrow";
      };
      font.family = font.mono;
    };
  };

  # --- USB drives ---
  # mounted under /run/media/$USER as soon as they are plugged in, with a
  # mako notification; udisks2 itself is in configuration.nix. No tray icon
  # (dwlb has no tray): `udiskie-umount -a` or yazi to unmount.
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };

  # --- Default applications (xdg-open, file pickers, links from apps) ---
  # HM owns ~/.config/mimeapps.list; force, because apps (Telegram and the
  # like) rewrite it on their own, and a stale mimeapps.list.hm-bak would
  # otherwise stop the next activation.
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      let
        pdf = "org.pwmt.zathura-pdf-mupdf.desktop";
        image = "imv.desktop";
        video = "mpv.desktop";
        browser = "firefox.desktop";
        telegram = "org.telegram.desktop.desktop";
        types = apps: lib.genAttrs apps;
      in
      {
        "application/pdf" = pdf;
      }
      // types [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/bmp"
        "image/tiff"
        "image/svg+xml"
        "image/avif"
        "image/heif"
        "image/jxl"
      ] (_: image)
      // types [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/quicktime"
        "video/x-msvideo"
        "video/mpeg"
        "video/ogg"
      ] (_: video)
      // types [ "text/html" "x-scheme-handler/http" "x-scheme-handler/https" ] (_: browser)
      // types [ "x-scheme-handler/tg" "x-scheme-handler/tonsite" "x-scheme-handler/ton" ] (_: telegram)
      // {
        "x-scheme-handler/discord" = "vesktop.desktop";
        "x-scheme-handler/spotify" = "spotify.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
      };
  };
  xdg.configFile."mimeapps.list".force = true;

  home.packages = with pkgs; [
    learnharness
    # --- GUI: work / study ---
    # firefox: programs.firefox in home/firefox/default.nix
    vesktop # Wayland-native Discord client
    telegram-desktop
    obsidian
    keepassxc
    zathura
    syncthing
    imv # images; mpv is programs.mpv above
    # official CEF client: librespot (spotify-player, ncspot) gets no audio
    # keys on this account, see librespot-org/librespot#1649
    spotify

    # --- TUI ---
    bluetui # Bluetooth, also opened by the bar's Bluetooth block

    # --- Gaming: user-level helpers (system-wide bits live in configuration.nix) ---
    protontricks
    mangohud
    (prismlauncher.override {
      jdks = [
        jdk25
        jdk21
        jdk17
        jdk8
      ];
    })
  ];
}
