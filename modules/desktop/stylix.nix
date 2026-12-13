{
  pkgs,
  theme,
  font,
  ...
}:

{
  # Stylix: one base16 palette and one set of fonts, written by it into the
  # configs of the programs it has a "target" for. Only the targets listed
  # here and in home/stylix.nix are on (autoEnable = false), so nothing gets
  # themed by surprise when a program is added. dwl, dwlb, the Firefox start
  # page and tuigreet have no target and still take theme/everforest.nix
  # directly.
  stylix = {
    enable = true;
    autoEnable = false;
    polarity = "dark";

    # theme/everforest.nix laid out as base16, the same roles as
    # base16-schemes' everforest.yaml (whose hex values are the same)
    base16Scheme = {
      scheme = "Everforest Dark Medium";
      author = "Sainnhe Park";
      base00 = theme.bg0; # background
      base01 = theme.bg1; # lighter background (status bars, ring)
      base02 = theme.bg3; # selection
      base03 = theme.grey1; # comments, dimmed
      base04 = theme.grey2; # dark foreground
      base05 = theme.fg; # text
      base06 = theme.light1;
      base07 = theme.light0;
      base08 = theme.red;
      base09 = theme.orange;
      base0A = theme.yellow;
      base0B = theme.green;
      base0C = theme.aqua;
      base0D = theme.blue;
      base0E = theme.purple;
      base0F = theme.grey2;
    };

    # Sizes are in pt and only reach GTK, Qt and mpv: the pixel-font
    # programs (ghostty, mako, fuzzel, swaylock, dwlb) keep their own px
    # sizes, see home/stylix.nix. sansSerif, serif and emoji stay at
    # Stylix's defaults (DejaVu Sans, DejaVu Serif, Noto Color Emoji).
    fonts.monospace = {
      package = pkgs.nerd-fonts.departure-mono;
      name = font.mono;
    };

    # Home Manager's home.pointerCursor: XCURSOR_THEME/SIZE, GTK, and
    # ~/.icons/default pointing at it, the theme dwl loads (it asks wlroots
    # for "default"). Size 24 because dwl hardcodes it: wlr_xcursor_manager
    # (NULL, 24) and XCURSOR_SIZE=24 for everything it starts.
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };

    targets = {
      console.enable = true; # TTY palette, so tuigreet's ANSI colors are Everforest
      fontconfig.enable = true; # the "monospace", "sans-serif", ... aliases
      font-packages.enable = true; # installs the fonts above
      gtk.enable = true; # programs.dconf, needed by the Home Manager GTK target
      qt.enable = true; # qt5ct + Kvantum, themed by the Home Manager Qt target
    };
  };
}
