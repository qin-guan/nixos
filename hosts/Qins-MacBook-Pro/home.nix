{
  inputs,
  username,
  pkgs,
  ...
}:

let
  llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in

{
  home.username = username;
  home.homeDirectory = "/Users/${username}";

  home.stateVersion = "26.05";

  imports = [ ./shell.nix ];

  # Most tools come from Homebrew (./homebrew.nix). These come from Nix
  # instead: devenv's docs install it with Nix, and Homebrew has no package
  # for the rest.
  home.packages = with pkgs; [
    just
    devenv
    devbox
    unstable.csharpier

    llm-agents.amp
    llm-agents.grok
    llm-agents.dsh
    # Homebrew's fx is a different tool (a JSON viewer).
    llm-agents.fx
  ];

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings.user.name = "Qin Guan";
    settings.user.email = "helloqinguan@gmail.com";

    signing = {
      format = "ssh";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMG541PzUmIDC9fHddbfj5ITp4d8c7jVxfLigCcd+jEp";
      signByDefault = true;
      signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
    };

  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = "no";
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };

    extraConfig = ''
      Host *
      	IdentityAgent "~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    '';
  };
}
