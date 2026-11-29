{ osConfig, lib, pkgs, ... }:

# Pop Shell: the auto-tiling extension from Pop!_OS's GNOME-based COSMIC.
# https://github.com/pop-os/shell
# Enabled when my.gnome.tiling = "pop-shell".
#
# Settings are left at upstream defaults; tweak them from the panel indicator
# or the extension's preferences. Pop!_OS also runs scripts/configure.sh to
# free clashing GNOME shortcuts; that isn't done here, so GNOME's own
# shortcuts stay as they are.

{
  config = lib.mkIf (osConfig.my.desktop == "gnome" && osConfig.my.gnome.tiling == "pop-shell") {
    programs.gnome-shell.extensions = [
      { package = pkgs.gnomeExtensions.pop-shell; }
    ];
  };
}
