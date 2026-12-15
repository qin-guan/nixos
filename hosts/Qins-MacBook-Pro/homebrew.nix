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

    # Spaceman's homebrew/cask entry is the original, stuck at 1.0; this tap
    # carries the maintained fork.
    taps = [
      "ruittenb/tap"
    ];

    # Paneru and OmniWM are both tiling window managers: run one at a time.
    # Paneru only starts once `paneru install && paneru start` sets up its
    # launch agent.
    brews = [
      "paneru"
    ];

    casks = [
      "omniwm"
      "ruittenb/tap/spaceman"
      "telegram"
      "whatsapp"
    ];
  };
}
