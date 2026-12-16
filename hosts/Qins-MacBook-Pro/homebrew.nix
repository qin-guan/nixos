{ username, ... }:

{
  # Installs and pins Homebrew itself.
  nix-homebrew = {
    enable = true;
    user = username;
  };

  # Declares what Homebrew installs.
  homebrew = {
    enable = true;

    # Uninstalls every formula, cask and tap not declared in this
    # configuration, so switching my.windowManager removes the previous cask.
    onActivation.cleanup = "uninstall";

    casks = [
      "little-snitch"
      "telegram"
      "whatsapp"
      "zen"
    ];
  };
}
