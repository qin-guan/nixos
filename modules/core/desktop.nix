{ config, lib, pkgs, ... }:

let
  desktop = config.my.desktop;
in
{
  options.my.desktop = lib.mkOption {
    type = lib.types.enum [
      "gnome"
      "plasma"
      "cosmic"
    ];
    default = "gnome";
    description = ''
      Which desktop environment to use. Switch it in hosts/<host>/default.nix
      and rebuild; the matching Home Manager config follows automatically.
    '';
  };

  options.my.gnome.tiling = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.enum [
        "mosaic"
        "paperwm"
        "pop-shell"
        "tiling-shell"
      ]
    );
    default = null;
    description = ''
      GNOME tiling extension to use, or null for none. Only one can be active
      because they all bind Super+Arrow keys. The Home Manager modules in
      modules/home/{mosaic,paperwm,pop-shell,tiling-shell}.nix read this. After
      switching, log out and back in: GNOME on Wayland only loads newly
      installed extensions at login.
    '';
  };

  config = lib.mkMerge [
    # The chosen desktop stays the login screen's default even when extra
    # sessions (modules/core/sessions.nix) try to claim it; niri's module sets
    # itself as the default with mkDefault.
    { services.displayManager.defaultSession = desktop; }

    # Each desktop's login screen is a mkDefault: with my.shell set, the
    # shell's greeter replaces Plasma's and COSMIC's (modules/core/sessions.nix).
    # GDM stays, since GNOME's lock screen needs it.

    (lib.mkIf (desktop == "gnome") {
      services.displayManager.gdm.enable = lib.mkDefault true;
      services.desktopManager.gnome.enable = true;

      # GNOME only sets its portal config (gnome-portals.conf) with mkDefault,
      # so an extra session that sets xdg.portal.configPackages (Umbriel does)
      # would replace it. Keep it at normal priority so the lists merge.
      xdg.portal.configPackages = [ pkgs.gnome-session ];

      environment.systemPackages = with pkgs; [
        # Themes the app titlebars
        qadwaitadecorations
        qadwaitadecorations-qt6
        # Themes the apps
        qgnomeplatform
        qgnomeplatform-qt6
      ];
    })

    (lib.mkIf (desktop == "plasma") {
      services.displayManager.plasma-login-manager.enable = lib.mkDefault true;
      services.desktopManager.plasma6.enable = true;
    })

    (lib.mkIf (desktop == "cosmic") {
      services.displayManager.cosmic-greeter.enable = lib.mkDefault true;
      services.desktopManager.cosmic.enable = true;
    })

    {
    # Enable CUPS to print documents.
    services.printing.enable = true;

    # Enable sound.
    # services.pulseaudio.enable = true;
    # OR
    services.pipewire = {
      enable = true;

      alsa = {
        enable = true;
        support32Bit = true;
      };

      pulse.enable = true;
    };

    # Enabled for Pipewire
    security.rtkit.enable = true;

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    }
  ];
}
