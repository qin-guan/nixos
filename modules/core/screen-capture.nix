{ config, lib, pkgs, ... }:

# Screenshots, screen recordings and screen sharing in the extra sessions
# (my.sessions), working as they do in GNOME.
#
# Apps (browsers, OBS, video calls) share and record the screen through the
# desktop portal. Each session routes ScreenCast and Screenshot to a backend
# that works on it: GNOME's on niri, Hyprland's and Umbriel's own, and wlr on
# Sway and Mango.
#
# GNOME's keys work in every session: Print selects an area, Shift+Print takes
# every monitor, Alt+Print the focused window, and Ctrl+Shift+Alt+R starts and
# stops a screen recording (click the monitor to record). They run
# screen-capture (screen-capture.sh), which saves where GNOME does
# (~/Pictures/Screenshots, ~/Videos/Screencasts) and copies screenshots to the
# clipboard. niri keeps its own screenshot UI for the screenshot keys.

let
  screen-capture = pkgs.writeShellApplication {
    name = "screen-capture";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.grim # screenshots, over wlr-screencopy
      pkgs.jq
      pkgs.libnotify
      pkgs.slurp # area and monitor selection
      pkgs.util-linux # setsid
      pkgs.wf-recorder # recordings, over wlr-screencopy
      pkgs.wl-clipboard
      pkgs.xdg-user-dirs
    ];
    text = builtins.readFile ./screen-capture.sh;
  };

  has = name: lib.elem name config.my.sessions;
in
{
  config = lib.mkIf (config.my.sessions != [ ]) (lib.mkMerge [
    {
      environment.systemPackages = [ screen-capture ];

      # Rendered into each compositor's config by modules/core/sessions.nix and
      # the Home Manager modules.
      my.sessionKeybinds = [
        {
          key = "Print";
          command = [ "screen-capture" "screenshot" "region" ];
          niri = "screenshot";
        }
        {
          key = "Shift+Print";
          command = [ "screen-capture" "screenshot" "screen" ];
          niri = "screenshot-screen";
        }
        {
          key = "Alt+Print";
          command = [ "screen-capture" "screenshot" "window" ];
          niri = "screenshot-window";
        }
        {
          key = "Ctrl+Shift+Alt+R";
          command = [ "screen-capture" "record" ];
        }
      ];
    }

    # xdg-desktop-portal-wlr asks which monitor to share when there is more
    # than one, but NixOS runs it with a fixed PATH that has none of the menus
    # it tries, so sharing fails with "no output found". slurp is on that
    # PATH: click the monitor to share.
    (lib.mkIf config.xdg.portal.wlr.enable {
      xdg.portal.wlr.settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${lib.getExe pkgs.slurp} -f %o -or";
      };
    })

    (lib.mkIf (has "mango") {
      # The mango module routes screenshots with a misspelt key
      # ("ScreenShot"), so they fall through to gtk, which can't take them.
      # It also installs the wlr portal without enabling its service config.
      xdg.portal.config.mango."org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      xdg.portal.wlr.enable = true;
    })
  ]);
}
