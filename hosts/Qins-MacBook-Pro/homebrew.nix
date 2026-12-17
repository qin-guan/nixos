{ username, ... }:

# Homebrew is the default source for Mac apps and CLIs. A tool comes from
# nixpkgs (see ./home.nix) only when Homebrew has no package for it, or when
# its own docs point Nix users at nixpkgs.

{
  # Installs and pins Homebrew itself.
  nix-homebrew = {
    enable = true;
    user = username;
  };

  # Declares what Homebrew installs.
  homebrew = {
    enable = true;

    # Puts `brew shellenv` in /etc/zshrc, so formulae and cask binaries in
    # /opt/homebrew/bin are on PATH.
    enableZshIntegration = true;

    # Uninstalls every formula, cask and tap not declared in this
    # configuration, so switching my.windowManager removes the previous cask.
    onActivation.cleanup = "uninstall";

    taps = [
      "dapr/tap" # dapr-cli: https://docs.dapr.io/getting-started/install-dapr-cli/
      "docker/tap" # sbx: https://github.com/docker/sbx-releases
      "microsoft/aspire" # aspire: https://aspire.dev/get-started/install-cli/
    ];

    brews = [
      # Shell. macOS ships zsh; ./shell.nix sources these plugins.
      "zsh-autosuggestions"
      "zsh-syntax-highlighting"
      "starship"
      "zoxide"
      "eza"
      "mise"

      # Version control
      "gh"
      "jj"
      "sapling"

      # Terminal utilities
      "neovim"
      "tmux"
      "tree"
      "tlrc"
      "ripgrep"
      "fzf"
      "bat"
      "jq"
      "fastfetch"
      "btop"
      "htop"
      "wget"
      # Homebrew's rclone cannot `rclone mount` (no FUSE); use `rclone nfsmount`.
      # https://rclone.org/install/#macos-brew
      "rclone"
      "nixfmt"
      "typst"

      # Networking
      "openconnect"
      "wireguard-tools"
      # Run `sudo netbird service install` once to start the daemon.
      "netbird"

      # Development
      # Keg-only: ./shell.nix puts its bin directory on PATH.
      "node@24"
      "dapr/tap/dapr-cli"
      "podman"
      "lima"
      "qemu"

      # AI coding agents
      "opencode"
      "kimi-code"
      "nono"
      "pi-coding-agent"
    ];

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

      # Browsers
      "google-chrome"
      "firefox"

      # Terminal and editors
      "ghostty"
      "zed"

      # JetBrains IDEs and Android
      "webstorm"
      "goland"
      "rider"
      "android-studio"

      # Office
      "libreoffice"
      "onlyoffice"

      # Chat and media
      "slack"
      "spotify"
      "vesktop"

      # Networking. Tailscale recommends the standalone app:
      # https://tailscale.com/kb/1065/macos-variants
      "cloudflare-warp"
      "tailscale-app"

      # Development
      "docker-desktop"
      "docker/tap/sbx"
      "flox"
      "microsoft/aspire/aspire"
      # Also links the `but` CLI.
      "gitbutler"

      # AI coding agents
      "claude-code"
      "codex"
      "opencode-desktop"
      "copilot-cli"
      "droid"
      "cursor-cli"
      "antigravity-cli"
      "grok-bot"
      "zcode"
      "t3-code"
      "paseo"

      # Fonts. Starship's nerd-font-symbols preset and eza icons need a
      # Nerd Font as the terminal font. macOS ships its own emoji font.
      "font-jetbrains-mono-nerd-font"
      "font-fontawesome"
      "font-inter"
      "font-ibm-plex-sans"
      "font-ibm-plex-serif"
      "font-ibm-plex-mono"
      "font-material-icons"
      "font-noto-sans"
      "font-noto-serif"
      "font-noto-sans-cjk"
      "font-noto-serif-cjk"
      "font-roboto"
      "font-roboto-mono"
    ];
  };
}
