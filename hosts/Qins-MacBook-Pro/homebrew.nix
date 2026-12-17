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
      "1password"
      "1password-cli"
      "crest-browser"
      "helium-browser"
      "little-snitch"
      "telegram"
      "whatsapp"
      "zen"
	"rex-app"
	"visual-studio-code"
	"intellij-idea"
    ];
  };
}
