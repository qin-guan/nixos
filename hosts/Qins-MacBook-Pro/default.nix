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
    ./launcher.nix
    ./window-manager.nix

    ../../modules/core/nixpkgs.nix
  ];

  nixpkgs.hostPlatform = system;

  networking.hostName = hostname;

  # One of "omniwm", "aerospace", "rift", "paneru", "spaceman", or null.
  my.windowManager = "paneru";

  # One of "alfred", "quicksilver", "monarch", "launchbar6", or null.
  my.launcher = "alfred";

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = 7;
}
