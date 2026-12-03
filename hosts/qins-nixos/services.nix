{ ... }:

{
  services.btrfs.autoScrub.enable = true;
  services.libinput.enable = true;

  # Battery/power reporting and the GNOME power mode selector. PPD replaces
  # tuned: they conflict, and GNOME's settings panel drives PPD.
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
}
