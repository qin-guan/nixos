{
  config,
  inputs,
  lib,
  username,
  ...
}:

# The tiling window manager, picked with my.windowManager. Each one runs its
# upstream default configuration.

let
  wm = config.my.windowManager;
  is = name: wm == name;
in
{
  options.my.windowManager = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.enum [
        "omniwm"
        "aerospace"
        "rift"
        "paneru"
        "spaceman"
      ]
    );
    default = null;
    description = ''
      Tiling window manager to install and run, or null for none. AeroSpace,
      Rift and Paneru are Nix packages started at login by launchd; OmniWM and
      Spaceman are Homebrew casks that start themselves once opened.
    '';
  };

  config = {
    # OmniWM: niri- and Hyprland-style layouts. https://omniwm.app
    # Spaceman: tiling around stable logical windows. https://anoma.ly/spaceman
    homebrew.casks = lib.optional (is "omniwm") "omniwm" ++ lib.optional (is "spaceman") "anomaly-spaceman";

    home-manager.sharedModules = [ inputs.paneru.homeModules.paneru ];

    home-manager.users.${username} =
      { pkgs, ... }:
      {
        # AeroSpace: i3-like workspaces. https://github.com/nikitabobko/AeroSpace
        programs.aerospace = lib.mkIf (is "aerospace") {
          enable = true;
          launchd.enable = true;
        };

        # Paneru: sliding, scrollable tiling. https://github.com/karinushka/paneru
        services.paneru.enable = is "paneru";

        # Rift: tiling, BSP, master-stack and scrolling layouts.
        # https://github.com/acsandmann/rift
        home.packages = lib.optional (is "rift") pkgs.rift-wm;

        # The agent `rift service install` writes, pointed at the Nix package.
        launchd.agents.rift = lib.mkIf (is "rift") {
          enable = true;
          config = {
            ProgramArguments = [ (lib.getExe pkgs.rift-wm) ];
            EnvironmentVariables = {
              # For the commands keys run.
              PATH = "/etc/profiles/per-user/${username}/bin:/run/current-system/sw/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin";
              RUST_LOG = "error,warn,info";
            };
            RunAtLoad = true;
            KeepAlive = {
              Crashed = true;
              SuccessfulExit = false;
            };
            StandardOutPath = "/tmp/rift.out.log";
            StandardErrorPath = "/tmp/rift.err.log";
            ProcessType = "Interactive";
            LimitLoadToSessionType = "Aqua";
            Nice = -20;
          };
        };
      };
  };
}
