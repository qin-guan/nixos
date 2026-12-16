{ config, lib, ... }:

# The app launcher, picked with my.launcher. Each one is a Homebrew cask.

let
  casks = {
    alfred = "alfred";
    quicksilver = "quicksilver";
    monarch = "monarch";
    launchbar6 = "launchbar";
  };
in
{
  options.my.launcher = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum (builtins.attrNames casks));
    default = null;
    description = "App launcher to install, or null for none.";
  };

  config.homebrew.casks = lib.optional (config.my.launcher != null) casks.${config.my.launcher};
}
