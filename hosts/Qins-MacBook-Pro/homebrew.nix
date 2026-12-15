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

    casks = [
      "telegram"
      "whatsapp"
    ];
  };
}
