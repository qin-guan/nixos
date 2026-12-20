{ config, lib, ... }:

# Shell and terminal tools on the Mac. The binaries come from Homebrew
# (./homebrew.nix). Home Manager writes the config: through the shared module
# with `package = null` where that module allows it, and by hand where it does
# not (starship, zoxide, mise, gh).

let
  brew = "/opt/homebrew";
in
{
  imports = [ ../../modules/home/eza.nix ];

  programs.eza.package = null;

  # Same aliases as modules/home/default.nix on NixOS.
  home.shellAliases = {
    ls = "eza";
    ll = "eza -la";
    la = "eza -a";
    lt = "eza --tree";
  };

  programs.zsh = {
    enable = true;
    # Use the zsh macOS ships.
    package = null;
    enableCompletion = true;

    initContent = lib.mkMerge [
      ''
        source ${brew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
        source /Users/qinguan/.config/op/plugins.sh

        eval "$(${brew}/bin/zoxide init zsh --cmd cd)"
        eval "$(${brew}/bin/mise activate zsh)"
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
    if [ -x ${brew}/bin/gh ]; then
      run ${brew}/bin/gh config set git_protocol ssh
    fi
  '';
}
