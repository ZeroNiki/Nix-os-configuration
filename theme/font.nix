# Monospace font of the whole desktop: ghostty, dwlb, fuzzel, mako,
# swaylock, the Firefox start page and fontconfig's "monospace". flake.nix
# passes it to every module as the `font` argument (home/desktop/common.nix,
# home/dwl/default.nix, home/firefox/default.nix, hosts/system/configuration.nix);
# the TTY uses the PSF build of Terminus (console.font there).
#
# Departure Mono: pixel font with Cyrillic, patched with the Nerd Font icons.
# It is drawn on an 11 px grid and is crisp only at multiples of it
# (11, 22, 33 px), so sizes are set in pixels where the program allows it.
# Previous font: "Terminess Nerd Font" (Terminus, bitmaps at 12-32 px).
{
  mono = "DepartureMono Nerd Font";
}
