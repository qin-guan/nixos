{ osConfig, lib, pkgs, ... }:

# Tiling Shell: layout-based tiling for GNOME (Windows 11 Snap Assistant and
# FancyZones style). https://github.com/domferr/tilingshell
#
# Settings are left at their defaults so the extension behaves as upstream
# intends; tweak them from the panel indicator or the extension's preferences.
#
# Unlike Pop Shell, no GNOME shortcuts need to be freed here. On enable, Tiling
# Shell unbinds the GNOME shortcuts it takes over (Super+Arrows, edge tiling)
# and puts back the originals when it is disabled.

{
  config = lib.mkIf (osConfig.my.desktop == "gnome" && osConfig.my.gnome.tiling == "tiling-shell") {
    programs.gnome-shell.extensions = [
      { package = pkgs.gnomeExtensions.tiling-shell; }
    ];
  };
}
