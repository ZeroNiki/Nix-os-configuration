# Everforest Dark Medium, hex without '#'. flake.nix passes it to every
# module as the `theme` argument: modules/desktop/stylix.nix (the base16
# scheme Stylix themes ghostty, mako, fuzzel, swaylock, GTK, Qt, the TTY and
# others with), home/dwl/default.nix (dwlb, config.h through its @key@
# placeholders, accent overrides for swaylock and fuzzel),
# home/desktop/common.nix (mako's accent) and home/firefox/default.nix
# (the start page).
{
  bgDim = "232a2e"; # darkest background
  bg0 = "2d353b"; # main background
  bg1 = "343f44";
  bg2 = "3d484d";
  bg3 = "475258"; # unfocused borders
  fg = "d3c6aa";
  light1 = "e6e2cc"; # Everforest Light bg3, base16's base06
  light0 = "fdf6e3"; # Everforest Light bg0, base16's base07
  grey1 = "859289"; # dimmed text
  grey2 = "9da9a0";
  red = "e67e80";
  orange = "e69875";
  yellow = "dbbc7f";
  green = "a7c080"; # accent
  aqua = "83c092";
  blue = "7fbbb3";
  purple = "d699b6";
}
