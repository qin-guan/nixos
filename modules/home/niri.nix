{ osConfig, lib, pkgs, ... }:

# niri's config (~/.config/niri/config.kdl): niri's stock config, included
# straight from the niri package so it follows niri updates, plus
# my.sessionKeybinds (modules/core/sessions.nix; its Super+Alt+L lock replaces
# the stock swaylock bind) and, with Dux as the shell, the launcher key from
# Dux's own niri template. A binds block replaces included binds of the same
# key; niri allows one binds block per file.

let
  stockConfig = pkgs.runCommand "niri-default-config.kdl" { } ''
    cp ${osConfig.programs.niri.package.src}/resources/default-config.kdl $out
  '';

  keybinds = import ../lib/keybinds.nix { inherit lib; };

  binds =
    map keybinds.niri osConfig.my.sessionKeybinds
    ++ lib.optional (osConfig.my.shell == "dux")
      ''Mod+Space hotkey-overlay-title="Application Launcher: Dux" { spawn "dms" "ipc" "call" "spotlight" "toggle"; }'';
in
{
  config = lib.mkIf (lib.elem "niri" osConfig.my.sessions) {
    xdg.configFile."niri/config.kdl" = {
      # Replaces niri's generated copy of its stock config, which the include
      # below brings back.
      force = true;
      text = ''
        // Managed by Home Manager (modules/home/niri.nix); edits are lost on
        // rebuild. niri's stock config:
        include "${stockConfig}"

        // Without this niri asks every app to draw its own title bar, and
        // Chromium-based apps (Spotify) fall back to a dated built-in frame.
        // With it, niri draws its focus ring instead; apps that insist on their
        // own title bar (GTK4/libadwaita) keep it. Restart apps after changing.
        prefer-no-csd

        binds {
        ${lib.concatMapStrings (bind: "    ${bind}\n") binds}}
      '';
    };
  };
}
