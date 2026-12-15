{ inputs, username, ... }:

{
  imports = [
    inputs.paneru.homeModules.paneru
  ];

  home.username = username;
  home.homeDirectory = "/Users/${username}";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  # Sliding, tiling window manager, run as a launchd agent. It shares the job
  # with OmniWM (a Homebrew cask): run one at a time.
  services.paneru.enable = true;
}
