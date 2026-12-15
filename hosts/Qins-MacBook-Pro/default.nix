{
  system,
  username,
  hostname,
  ...
}:

{
  imports = [
    ./home-manager.nix
    ./homebrew.nix

    ../../modules/core/nixpkgs.nix
  ];

  nixpkgs.hostPlatform = system;

  networking.hostName = hostname;

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = 7;
}
