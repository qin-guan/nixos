{
  system,
  username,
  hostname,
  ...
}:

{
  imports = [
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

  system.stateVersion = 6;
}
