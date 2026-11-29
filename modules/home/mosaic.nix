{ osConfig, lib, pkgs, ... }:

# Mosaic: a Pop Shell fork aiming for simple keyboard-driven tiling with
# minimal configuration. https://github.com/jardon/gnome-mosaic
# Enabled when my.gnome.tiling = "mosaic".
#
# Settings are left at upstream defaults; tweak them from the panel indicator
# or the extension's preferences. Like Pop Shell, upstream's local install also
# changes some GNOME shortcuts that clash with Mosaic's; that isn't done here,
# so GNOME's own shortcuts stay as they are.

{
  config = lib.mkIf (osConfig.my.desktop == "gnome" && osConfig.my.gnome.tiling == "mosaic") {
    programs.gnome-shell.extensions = [
      { package = pkgs.gnomeExtensions.mosaic; }
    ];
  };
}
