_:

{
  # Home Manager half of Stylix, settings come from the system
  # (modules/desktop/stylix.nix: palette, fonts, autoEnable = false).
  # Each target writes its colors into that program's config; where the
  # look differs from Stylix's roles (green accent instead of blue, px font
  # sizes) the program's own module overrides it with lib.mkForce.
  stylix.targets = {
    # fonts.enable = false: Stylix sets sizes in pt (fuzzel via size=, which
    # scales by monitor DPI), Departure Mono is crisp only at 11 px steps
    ghostty = {
      enable = true;
      fonts.enable = false;
    };
    mako = {
      enable = true;
      fonts.enable = false;
    };
    fuzzel = {
      enable = true;
      fonts.enable = false;
    };
    swaylock = {
      enable = true;
      image.enable = false; # keep swaylock-effects' blurred screenshot
    };

    bat.enable = true;
    btop.enable = true;
    fzf.enable = true;
    yazi.enable = true;
    starship.enable = true; # palette for the ANSI names in home/shell.nix
    tmux.enable = true;
    mpv.enable = true;

    gtk.enable = true;
    qt.enable = true;
  };

  # The freedesktop "prefer dark" flag (portal org.freedesktop.appearance
  # color-scheme, served by xdg-desktop-portal-gtk from this dconf key).
  # Stylix sets it only in its GNOME target; without it the portal answers
  # "no preference" and apps that ask it (KeePassXC's "auto" theme,
  # Electron, Firefox, libadwaita) go light.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
