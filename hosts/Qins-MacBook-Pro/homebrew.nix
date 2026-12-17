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

      # Development
      "podman"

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

      # Terminal and editors
      "ghostty"
      "zed"

      # JetBrains and Android
      "goland"
      "android-studio"

      # Chat and media
      "slack"
      "spotify"
      "vesktop"

      # Development
      "flox"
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
