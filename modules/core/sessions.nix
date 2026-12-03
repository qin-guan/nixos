{ config, lib, pkgs, ... }:

# Extra Wayland sessions to try alongside the main desktop (my.desktop), and
# the desktop shell that runs inside them. Pick what gets installed here, then
# choose between them at the login screen. Compositors and shells run their
# upstream default configuration, so the apps those defaults launch are
# installed with them.

let
  sessions = config.my.sessions;
  shell = config.my.shell;
  has = name: lib.elem name sessions;

  # How a shell hooks into each session (from upstream's noctalia.service):
  # wanted by the unit the session starts, and after the compositor when it
  # runs as a service. The session targets are only started once the
  # compositor is ready, so they need no ordering.
  sessionHooks = {
    niri = {
      wantedBy = "niri.service";
      after = [ "niri.service" ];
    };
    umbriel = {
      wantedBy = "umbriel-session.target";
      after = [ "umbriel.service" ];
    };
    hyprland = {
      wantedBy = "hyprland-session.target";
      after = [ ];
    };
    mango = {
      wantedBy = "mango-session.target";
      after = [ ];
    };
    sway = {
      wantedBy = "sway-session.target";
      after = [ ];
    };
  };
  hooks = map (s: sessionHooks.${s}) sessions;
  shellWantedBy = map (h: h.wantedBy) hooks;
  shellAfter = lib.concatMap (h: h.after) hooks;

  # Apps started from the shell's launcher inherit its environment. NixOS
  # gives its units the store paths of tzdata and the locale archive
  # (systemd.globalEnvironment); Flatpak only finds the time zone when TZDIR is
  # /etc/zoneinfo, so apps launched from the shell fell back to UTC. Unset
  # them so the shell gets the session's values, like GNOME's apps.
  sessionEnvironment = {
    TZDIR = null;
    LOCALE_ARCHIVE = null;
  };

  # Dux Greeter runs inside one of these compositors; niri, which Dux is built
  # around, first. Mango is left out: the greeter module looks for it as
  # programs.mangowc, which doesn't exist.
  duxGreeterCompositor = lib.findFirst has null [
    "niri"
    "hyprland"
    "sway"
  ];

  # The shell's greeter replaces the main desktop's login screen, except GDM:
  # GNOME Shell only enables its lock screen when GDM is running (its
  # LoginManager.canLock() asks GDM for its version), and GDM checks the
  # password to unlock.
  shellGreeter = shell != null && config.my.desktop != "gnome";

  # The shell's lock screen, or swaylock without a shell.
  lockCommand =
    if shell == null then
      [ "swaylock" ]
    else
      {
        dux = [ "dms" "ipc" "call" "lock" "lock" ];
        noctalia = [ "noctalia" "msg" "session" "lock" ];
      }
      .${shell};

  # my.sessionKeybinds, and how each compositor writes them. The Home Manager
  # modules for niri and Hyprland render their own.
  binds = config.my.sessionKeybinds;
  keybinds = import ../lib/keybinds.nix { inherit lib; };
  hasBinds = name: has name && binds != [ ];
in
{
  options.my.sessions = lib.mkOption {
    type = lib.types.listOf (
      lib.types.enum [
        "niri"
        "umbriel"
        "hyprland"
        "mango"
        "sway"
      ]
    );
    default = [ ];
    description = ''
      Extra compositor sessions to install. Each one shows up at the login
      screen next to the main desktop.
    '';
  };

  options.my.shell = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.enum [
        "noctalia"
        "dux"
      ]
    );
    default = null;
    description = ''
      Desktop shell (bar, launcher, notifications, lock screen) started inside
      the sessions in my.sessions, or null for none. It never starts in the
      main desktop. Its companion apps are installed with it, and its greeter
      replaces the main desktop's login screen, except GDM, which GNOME's lock
      screen needs.
    '';
  };

  options.my.sessionKeybinds = lib.mkOption {
    type = lib.types.listOf (
      lib.types.submodule {
        options = {
          key = lib.mkOption {
            type = lib.types.strMatching "((Super|Ctrl|Alt|Shift)\\+)*[^+]+";
            example = "Ctrl+Shift+Alt+R";
            description = ''
              Modifiers (Super, Ctrl, Alt, Shift) and an XKB key name, joined
              with "+".
            '';
          };
          command = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            example = [
              "screen-capture"
              "record"
            ];
            description = "Program and arguments the key runs.";
          };
          niri = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            example = "screenshot-screen";
            description = "niri action to bind instead of running the command.";
          };
        };
      }
    );
    default = [ ];
    description = ''
      Keys added to every session in my.sessions, on top of each compositor's
      stock keys.
    '';
  };

  config = lib.mkMerge [
    # niri: scrollable tiling. https://github.com/YaLTeR/niri
    (lib.mkIf (has "niri") {
      programs.niri.enable = true;

      environment.systemPackages = [
        pkgs.alacritty # Mod+T
        pkgs.fuzzel # Mod+D
        pkgs.swaylock # Super+Alt+L
        pkgs.playerctl # media keys
        pkgs.brightnessctl # brightness keys
        pkgs.xwayland-satellite # X11 apps; niri starts it when it's on PATH
      ]
      # Started at login by niri's default config. A shell replaces it; the
      # spawn then fails harmlessly.
      ++ lib.optional (shell == null) pkgs.waybar;

      # swaylock authenticates through its own PAM service.
      security.pam.services.swaylock = { };
    })

    # Umbriel: scrolling, dwindle, master and stacking layouts, built to pair
    # with Noctalia. https://github.com/noctalia-dev/umbriel
    (lib.mkIf (has "umbriel") {
      programs.umbriel.enable = true;

      environment.systemPackages = [
        pkgs.kitty # Mod+Return
      ];
    })

    # Umbriel reads this when there is no ~/.config/umbriel/config.toml. The
    # stock config's keybinds merge with these.
    (lib.mkIf (hasBinds "umbriel") {
      environment.etc."xdg/umbriel/config.toml".source = (pkgs.formats.toml { }).generate "umbriel-config.toml" {
        include.files = [ "${config.programs.umbriel.package}/share/umbriel/config.toml" ];
        keybinds = lib.listToAttrs (map keybinds.umbriel binds);
      };
    })

    # Many of the session targets shells hook into ship with the compositor
    # package. The user manager doesn't search the system profile, so they are
    # installed through systemd.packages.

    # Hyprland: scrolling, dwindle and master layouts. https://hypr.land
    (lib.mkIf (has "hyprland") {
      programs.hyprland.enable = true;

      # Hyprland starts hyprland-session.target once it's ready.
      systemd.packages = [ config.programs.hyprland.package ];

      # Hyprland's portal config is only a mkDefault, which GNOME's entry in
      # desktop.nix would replace. Keep both.
      xdg.portal.configPackages = [ config.programs.hyprland.package ];

      environment.systemPackages = [
        pkgs.kitty # Super+Q
        pkgs.kdePackages.dolphin # Super+E
        pkgs.hyprlauncher # Super+R
      ];
    })

    # Mango: dwl-based, with scroller, dwindle, master-stack, grid and more.
    # https://github.com/mangowm/mango
    (lib.mkIf (has "mango") {
      programs.mango.enable = true;

      # Mango starts mango-session.target once it's ready.
      systemd.packages = [ config.programs.mango.package ];

      # Mango looks for its stock config in /etc/mango, but the package
      # installs it under its own etc/ and the module doesn't link it, so
      # Mango reports "Failed to open config file". Source the stock config,
      # then add my.sessionKeybinds.
      environment.etc."mango/config.conf".text = lib.concatLines (
        [ "source=${config.programs.mango.package}/etc/mango/config.conf" ] ++ map keybinds.mango binds
      );

      environment.systemPackages = [
        pkgs.foot # Alt+Return
        pkgs.rofi # Alt+Space
      ];
    })

    # Sway: i3-style manual tiling. Its module installs what the stock config
    # calls (foot, wmenu, swaylock, ...) and starts sway-session.target. The
    # stock config always runs swaybar, so a shell adds a second bar.
    (lib.mkIf (has "sway") {
      programs.sway.enable = true;
    })

    # Included by Sway's stock config. Later binds replace earlier ones.
    (lib.mkIf (hasBinds "sway") {
      environment.etc."sway/config.d/keybinds.conf".text = lib.concatLines (map keybinds.sway binds);
    })

    # Locking, in every session. Super+Alt+L is niri's and Dux's lock key
    # (Super+L moves focus in niri, Sway and Umbriel). Every compositor here
    # supports ext-session-lock, which the lock screens use.
    (lib.mkIf (sessions != [ ]) {
      my.sessionKeybinds = [
        {
          key = "Super+Alt+L";
          command = lockCommand;
        }
      ];
    })

    # Without a shell, swaylock is the lock screen, and swayidle locks before
    # sleep and on `loginctl lock-session`, as GNOME and the shells do.
    (lib.mkIf (sessions != [ ] && shell == null) {
      environment.systemPackages = [ pkgs.swaylock ];
      security.pam.services.swaylock = { };

      systemd.user.services.swayidle-lock = {
        description = "Lock the screen before sleep";
        partOf = [ "graphical-session.target" ];
        after = shellAfter;
        wantedBy = shellWantedBy;
        serviceConfig = {
          # -w waits for swaylock -f, which returns once the screen is locked.
          ExecStart = lib.escapeShellArgs [
            (lib.getExe pkgs.swayidle)
            "-w"
            "before-sleep"
            "${lib.getExe pkgs.swaylock} -f"
            "lock"
            "${lib.getExe pkgs.swaylock} -f"
          ];
          Restart = "on-failure";
        };
      };
    })

    (lib.mkIf (shell != null) {
      assertions = [
        {
          assertion = sessions != [ ];
          message = ''my.shell = "${shell}" needs at least one session in my.sessions to run in.'';
        }
      ];
    })

    # The shell's greeter (below) is the login screen for every session, the
    # main desktop included. It remembers the last session.
    (lib.mkIf shellGreeter {
      services.displayManager = {
        plasma-login-manager.enable = false;
        cosmic-greeter.enable = false;
      };
    })

    # Noctalia: bar, launcher, notifications, lock screen and more.
    # https://github.com/noctalia-dev/noctalia
    (lib.mkIf (shell == "noctalia") {
      programs.noctalia = {
        enable = true;
        # NetworkManager, bluetooth, UPower, power profiles (mkDefaults).
        recommendedServices.enable = true;
      };

      # Mirrors upstream's noctalia.service. Not tied to graphical-session.target
      # alone, which GNOME reaches too: only the selected sessions pull it in.
      systemd.user.services.noctalia = {
        description = "Noctalia Wayland shell";
        documentation = [ "https://docs.noctalia.dev" ];
        partOf = [ "graphical-session.target" ];
        before = [ "graphical-session.target" ];
        after = shellAfter;
        wantedBy = shellWantedBy;
        environment = sessionEnvironment;
        enableDefaultPath = false;
        serviceConfig = {
          Type = "notify";
          ExecStart = lib.getExe config.programs.noctalia.package;
          Restart = "on-failure";
        };
      };

      # Noctalia's greetd greeter. `noctalia msg greeter-sync` copies the
      # shell's wallpaper and colors to it. (Luciole, Noctalia's file manager,
      # isn't in nixpkgs yet.)
      services.displayManager.noctalia-greeter.enable = shellGreeter;
    })

    # Dux Shell (formerly DankMaterialShell): Quickshell-based shell.
    # https://github.com/duxlabs-dev/dux-shell
    (lib.mkIf (shell == "dux") {
      programs.dux-shell = {
        enable = true;

        # On the lock screen, Esc with nothing typed turns the screens off, as
        # on GNOME and Plasma. Dux's Esc only clears the password. The shell's
        # QML lives in ../quickshell, outside the Go module the build starts
        # in, and is read-only until made writable.
        package = pkgs.dux-shell.overrideAttrs (old: {
          prePatch = (old.prePatch or "") + ''
            chmod -R u+w ../quickshell
          '';
          patches = (old.patches or [ ]) ++ [ ./patches/dux-shell-lock-escape-screens-off.patch ];
          patchFlags = [
            "-p1"
            "-d"
            ".."
          ];
        });
      };

      # The module installs the packaged dms.service and has it wanted by
      # graphical-session.target, which GNOME reaches too. Only the selected
      # sessions pull it in instead.
      systemd.user.services.dms = {
        wantedBy = lib.mkForce shellWantedBy;
        after = shellAfter;
        environment = sessionEnvironment;
      };

      # The other Dux Labs apps nixpkgs packages (dux-edit and dux-icons
      # aren't yet), at their module defaults.
      programs.dux-calendar.enable = true; # dcal
      programs.dux-files.enable = true; # dfiles
      programs.dux-search.enable = true; # dsearch, indexes files for Dux's search
      environment.systemPackages = [ pkgs.dux-gop ]; # dgop, system monitoring for Dux

      # Dux doesn't lock before suspend by default (lockBeforeSuspend is
      # false); GNOME and Noctalia do. Dux's administrator policy pins it on.
      environment.etc."dms/cli-policy.json".text = builtins.toJSON {
        lock_settings.lockBeforeSuspend = true;
      };

      # Dux's greetd greeter, run inside one of the selected compositors.
      assertions = [
        {
          assertion = !shellGreeter || duxGreeterCompositor != null;
          message = ''Dux Greeter needs one of niri, hyprland or sway in my.sessions.'';
        }
      ];
      services.displayManager.dux-greeter = lib.mkIf (shellGreeter && duxGreeterCompositor != null) {
        enable = true;
        compositor.name = duxGreeterCompositor;

        # dux-greeter 2.1.2 starts sessions with XDG_SESSION_TYPE,
        # XDG_SESSION_DESKTOP, DESKTOP_SESSION and XDG_CURRENT_DESKTOP set
        # twice. GNOME relaunches through the login shell (zsh, which keeps
        # duplicates), systemd then rejects its environment upload, and GNOME
        # Shell refuses to start. Drop the patch once upstream sets them in
        # place.
        package = pkgs.dux-greeter.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./patches/dux-greeter-session-env.patch ];
        });
      };
    })
  ];
}
