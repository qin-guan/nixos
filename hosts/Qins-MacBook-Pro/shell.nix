{ config, lib, ... }:

# Shell and terminal tools on the Mac. The binaries come from Homebrew
# (./homebrew.nix). Home Manager writes the config: through the shared module
# with `package = null` where that module allows it, and by hand where it does
# not (starship, zoxide, mise, gh).

let
  brew = "/opt/homebrew";
in
{
  imports = [
    ../../modules/home/eza.nix
    ../../modules/home/jujutsu.nix
    ../../modules/home/sapling.nix
  ];

  programs.eza.package = null;
  programs.jujutsu.package = null;
  programs.sapling.package = null;

  # Same aliases as modules/home/default.nix on NixOS.
  home.shellAliases = {
    ls = "eza";
    ll = "eza -la";
    la = "eza -a";
    lt = "eza --tree";
  };

  home.sessionPath = [
    # node@24 is keg-only.
    "${brew}/opt/node@24/bin"
    # dotnetup's installer drops its binary here, outside Homebrew and Nix.
    "$HOME/.dotnetup"
  ];

  programs.zsh = {
    enable = true;
    # Use the zsh macOS ships.
    package = null;
    enableCompletion = true;

    initContent = lib.mkMerge [
      ''
        source ${brew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh

        eval "$(${brew}/bin/starship init zsh)"
        eval "$(${brew}/bin/zoxide init zsh --cmd cd)"
        eval "$(${brew}/bin/mise activate zsh)"

        if [ -x "$HOME/.dotnetup/dotnetup" ]; then
          eval "$("$HOME/.dotnetup/dotnetup" env script --shell zsh --dotnet --dotnetup)"
        fi
      ''
      # zsh-syntax-highlighting must be sourced last.
      (lib.mkAfter ''
        source ${brew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
      '')
    ];
  };

  # Same settings as programs.starship and programs.gh on NixOS, applied with
  # the Homebrew binaries. Both files stay writable.
  home.activation.brewToolConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -x ${brew}/bin/starship ]; then
      run ${brew}/bin/starship preset nerd-font-symbols -o ${config.xdg.configHome}/starship.toml
    fi
    if [ -x ${brew}/bin/gh ]; then
      run ${brew}/bin/gh config set git_protocol ssh
    fi
  '';
}
