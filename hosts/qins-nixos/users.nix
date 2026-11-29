{ username, pkgs, ... }:

{
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      # Lets secret agents (Noctalia, nm-applet) hand VPN secrets to
      # NetworkManager; without it, NM drops them and logins fail.
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };
}
