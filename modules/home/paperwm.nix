{ osConfig, lib, pkgs, ... }:

# PaperWM: scrollable tiling, with windows laid out on an endless horizontal
# strip per workspace. https://github.com/paperwm/PaperWM
# Enabled when my.gnome.tiling = "paperwm".
#
# Settings are left at upstream defaults; tweak them from the extension's
# preferences. PaperWM turns off the GNOME settings it can't work with
# (edge-tiling, workspaces-only-on-primary, attach-modal-dialogs) while it runs
# and restores them when disabled.

let
  # nixpkgs packages PaperWM from extensions.gnome.org, whose latest upload
  # (v148) only declares GNOME 45-50, so GNOME 51 refuses to load it. Upstream's
  # v51.0.0 release adds GNOME 51 but hasn't reached extensions.gnome.org yet
  # (https://github.com/paperwm/PaperWM/issues/1212). Build that release
  # instead. Drop this once pkgs.gnomeExtensions.paperwm supports GNOME 51.
  paperwm = pkgs.gnomeExtensions.paperwm.overrideAttrs {
    version = "51.0.0";
    src = pkgs.fetchFromGitHub {
      owner = "paperwm";
      repo = "PaperWM";
      tag = "v51.0.0";
      hash = "sha256-m01roFOC/iGHWlKer6X/Qn+MWDl6NJ1YG0KPz3IiqH4=";
    };
  };
in
{
  config = lib.mkIf (osConfig.my.desktop == "gnome" && osConfig.my.gnome.tiling == "paperwm") {
    programs.gnome-shell.extensions = [
      { package = paperwm; }
    ];
  };
}
