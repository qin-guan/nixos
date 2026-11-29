{ osConfig, lib, ... }:

# Hyprland's config (~/.config/hypr/hyprland.lua): Hyprland's stock config,
# run straight from the Hyprland package so it follows Hyprland updates, plus
# my.sessionKeybinds (modules/core/sessions.nix). Hyprland only reads its
# config from here, so Home Manager owns the file.
#
# Dux writes its monitor layout to ~/.config/hypr/dms/outputs.lua and adds a
# require line for it when it's missing; the line below is the one it looks
# for, wrapped so a missing file isn't an error.

let
  keybinds = import ../lib/keybinds.nix { inherit lib; };
  binds = osConfig.my.sessionKeybinds;
in
{
  config = lib.mkIf (lib.elem "hyprland" osConfig.my.sessions && binds != [ ]) {
    xdg.configFile."hypr/hyprland.lua" = {
      # Replaces the copy of the stock config Hyprland generated on first
      # start, which the dofile below brings back.
      force = true;
      text = ''
        -- Managed by Home Manager (modules/home/hyprland.nix); edits are lost
        -- on rebuild. Hyprland's stock config:
        dofile("${osConfig.programs.hyprland.package}/share/hypr/hyprland.lua")

        ${lib.concatLines (map keybinds.hyprland binds)}
        -- Dux's monitor layout
        pcall(function() require("dms.outputs") end)
      '';
    };
  };
}
