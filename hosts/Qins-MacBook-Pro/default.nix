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

  # One of "omniwm", "rift", "paneru", "spaceman", or null.
  my.windowManager = "spaceman";

  # One of "alfred", "monarch", or null.
  my.launcher = "alfred";

  system.primaryUser = username;
  users.users.${username}.home = "/Users/${username}";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Prebuilt packages from the llm-agents flake (see ./home.nix).
  nix.settings.extra-substituters = [ "https://cache.numtide.com" ];
  nix.settings.extra-trusted-public-keys = [
    "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
  ];

  system.stateVersion = 7;
}
