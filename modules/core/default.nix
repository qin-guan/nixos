{ ... }:

{
  imports = [
    ./android.nix
    ./appimage.nix
    ./boot.nix
    ./maintenance.nix
    ./ddc.nix
    ./tailscale.nix
    ./netbird.nix
    ./nixpkgs.nix
    ./packages.nix
    ./libreoffice.nix
    ./onlyoffice.nix
    ./desktop.nix
    ./sessions.nix
    ./screen-capture.nix
    ./flatpak.nix
    ./fonts.nix
    ./jetbrains.nix
    ./nix-ld.nix
    ./fcitx5.nix
    ./flox.nix
    ./virtualisation.nix
  ];
}
