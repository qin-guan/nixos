{ username, ... }:

{
  home.username = username;
  home.homeDirectory = "/Users/${username}";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
