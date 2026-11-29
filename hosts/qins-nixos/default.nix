{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./networking.nix
    ./packages.nix
    ./services.nix
    ./users.nix
    ./home-manager.nix

    ../../modules/core
    ../../modules/drivers/nvidia-laptop.nix
  ];

  # Desktop environment: "gnome", "plasma" or "cosmic". Rebuild after changing.
  my.desktop = "gnome";

  # GNOME tiling extension: "mosaic", "paperwm", "pop-shell", "tiling-shell"
  # or null.
  my.gnome.tiling = "paperwm";

  # Extra login sessions ("niri", "umbriel", "hyprland", "mango", "sway") and
  # the shell inside them ("noctalia", "dux" or null). GNOME stays the default
  # at the login screen.
  my.sessions = [
    "niri"
    "umbriel"
    "hyprland"
    "mango"
    "sway"
  ];
  my.shell = "noctalia";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.settings.extra-substituters = [
    "https://ghostty.cachix.org"
    "https://qinguan.cachix.org"
    "https://cache.numtide.com"
    "https://cache.flox.dev"
  ];

  nix.settings.extra-trusted-public-keys = [
    "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
    "qinguan.cachix.org-1:IT9vXH44tSLMuuB9QKnuh606L1IDrRu72rtz/kyQPTA="
    "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
    "floxhub-1:0QOAlcobcEvq1mqEf4qAYCaWnTTOXpyoRv/PmqfSixM="
  ];

  # See ./users.nix and ../../modules/core/users.nix for user configuration.
  programs.zsh.enable = true;

  services.udev.extraRules = ''
    # Keychron Launcher WebHID access
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="d044", MODE="0666", GROUP="input", TAG+="uaccess"
  '';

  system.stateVersion = "26.05";
}
