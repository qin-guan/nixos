# Alternative login sessions (niri, Umbriel) and shells (Noctalia)

## Intent

GNOME stays the main desktop. Make it easy to try other Wayland compositors
and desktop shells side by side: pick which ones are installed in the NixOS
config, then choose between them at the login screen. Hyprland is removed.

## Goals

- `my.sessions` (list, default `[]`): extra compositor sessions installed and
  listed at the login screen. Initially `"niri"` and `"umbriel"`.
- `my.shell` (`null` or `"noctalia"`, default `null`): desktop shell that runs
  inside those sessions.
- Every compositor and shell runs its upstream default configuration, with
  the apps that configuration calls installed so the defaults work.
- Remove `programs.hyprland` entirely.

## Non-goals / anti-goals

- No custom compositor or shell configuration (no Home Manager `settings`,
  no rebinding).
- Selecting extra sessions must not change the default login session, and a
  shell must never start inside GNOME (or Plasma/COSMIC).

## Approaches

1. Always install everything, pick at login (how Hyprland worked): simplest,
   but each session's side effects apply even when unused (niri's module makes
   itself the default session).
2. Config toggle only, one session at a time: clean, but comparing sessions
   needs a rebuild each time.
3. **Chosen:** config list decides what is installed; the login screen picks
   between them. Trying something new is a one-line change; comparing is a
   log-out away.

## Design

- New `modules/core/sessions.nix` (imported via `modules/core/default.nix`)
  defines `my.sessions` and `my.shell` and uses the nixpkgs modules
  `programs.niri`, `programs.umbriel` and `programs.noctalia`.
- `modules/core/desktop.nix`: drop `programs.hyprland.enable`; pin
  `services.displayManager.defaultSession` to the `my.desktop` session
  (`gnome`, `plasma`, `cosmic`) so niri's `mkDefault "niri"` doesn't win.
- niri: install what its stock config spawns: alacritty (Mod+T), fuzzel
  (Mod+D), swaylock (Super+Alt+L, plus `security.pam.services.swaylock`),
  playerctl and brightnessctl (media/brightness keys), and xwayland-satellite
  for X11 apps. waybar (spawned at startup) only when `my.shell = null`;
  otherwise niri's waybar spawn fails harmlessly and Noctalia is the bar.
- Umbriel: install kitty (stock Mod+Return). Its stock Mod key opens the
  Noctalia launcher, so it is bare without `my.shell = "noctalia"`.
- Noctalia: systemd user service `WantedBy`/`After` each selected session's
  unit (`umbriel-session.target`, `niri.service`), mirroring upstream's
  `noctalia.service`; never tied to `graphical-session.target` alone.
- Host `qins-nixos`: `my.sessions = [ "niri" "umbriel" ]`,
  `my.shell = "noctalia"`.

## Extension (2026-11-28): more sessions, Dux

- `my.sessions` adds `"hyprland"`, `"mango"`, `"sway"`, `"labwc"`,
  `"miracle-wm"` (nixpkgs `programs.hyprland`, `programs.mango`,
  `programs.sway`, `programs.labwc`, `programs.wayland.miracle-wm`).
  scroll is skipped: not packaged in nixpkgs, no upstream flake.
- `my.shell` adds `"dux"` (Dux Shell, formerly DankMaterialShell;
  `programs.dux-shell`, unit `dms.service`).
- Shells attach per session without compositor config: niri `niri.service`,
  Umbriel `umbriel-session.target`, and `hyprland-session.target`,
  `mango-session.target`, `sway-session.target`, `labwc-session.target`,
  `miracle-wm-session.target`. Hyprland, Mango and Miracle WM start theirs;
  NixOS's Sway module starts `sway-session.target`; labwc never starts its
  own, so a system-wide `/etc/xdg/labwc/autostart` starts it (the line
  Noctalia's docs give; a user `~/.config/labwc/autostart` replaces it).
  Package-provided targets need `systemd.packages`, since the user manager
  doesn't search the system profile.
- Apps the stock configs call: Hyprland kitty, Dolphin, hyprlauncher; Mango
  foot, rofi; labwc foot, pactl (pulseaudio), brightnessctl; Miracle WM kitty
  (its sensible-terminal list lacks foot/ghostty); Sway's module already
  installs its own (foot, wmenu, swaylock, ...).
- Hyprland's portal config (`configPackages`, mkDefault) must be pinned too,
  or GNOME's normal-priority entry drops it.
- Accepted at defaults: Sway's stock swaybar runs alongside a shell; Noctalia
  doesn't list Miracle WM as supported; Mango's modifier is Alt.

## Extension (2026-11-28, later): complete shells, Miracle

- A shell brings its greeter, which replaces the main desktop's login
  screen for every session (GDM, Plasma Login Manager or COSMIC Greeter
  become mkDefaults): Dux Greeter (`services.displayManager.dux-greeter`, run
  in the first of niri, hyprland, sway, labwc, miracle-wm in `my.sessions`;
  Mango is skipped because the module looks for `programs.mangowc`) or
  Noctalia Greeter. Without a shell, the desktop's own login screen stays.
  Applying this needs `nixos-rebuild boot` and a reboot: `switch` would stop
  GDM and the running session.
- Dux also installs `programs.dux-calendar`, `dux-files`, `dux-search` (module
  defaults) and `dux-gop`. dux-edit, dux-icons and Noctalia's Luciole aren't in
  nixpkgs and are skipped until they are.
- niri with Dux: Home Manager owns `~/.config/niri/config.kdl` as an include
  of niri's stock config plus Dux's launcher (Mod+Space) and lock
  (Super+Alt+L) binds; later binds replace earlier ones of the same key.
- Miracle: `/etc/xdg/miracle-wm.config` drops `zwp_input_method_v1` (Mir 2.30
  double free when fcitx5 destroys an input-method-v1 context; v2 stays).
  `~/.config/miracle-wm/config.yaml` follows Fedora's Miracle spin config
  (https://pagure.io/fedora-miracle/miracle-wm-config): gaps, border,
  Super+Shift+Space floating, Super+D launcher, Super+Shift+E power menu,
  using Dux's or Noctalia's commands, or without a shell Fedora's earlier nwg
  setup (nwg-panel, nwg-dock, swaybg, nwg-drawer, nwg-bar, plus the spin's
  foot, imv, Thunar, swaylock, nm-applet; brightnessctl for the removed light).
  Keys use Miracle 0.11's XKB names.
- Fixes found after first boot with the greeter: dux-greeter 2.1.2's
  `launch-session` appends XDG_SESSION_TYPE, XDG_SESSION_DESKTOP,
  DESKTOP_SESSION and XDG_CURRENT_DESKTOP to an environment that already has
  them; GNOME's relaunch through zsh keeps the duplicates, systemd rejects its
  environment upload, and GNOME Shell's AssertEnvironment fails. Patched
  (`modules/core/patches/dux-greeter-session-env.patch`) until upstream fixes
  it. xdg-desktop-portal-wlr gets slurp as its output chooser, since its
  service PATH has none of the menus it tries.
- The greeter lists every session file in the system profile, so Hyprland's
  "uwsm-managed" entry shows up although `programs.uwsm` is off; it fails
  until uwsm is enabled.

## Extension (2026-11-28, last): screen capture; labwc and Miracle removed

- labwc and Miracle WM are removed from `my.sessions` and the modules (no
  longer needed); the notes above about them are history.
- Screenshots, recordings and screen sharing work in every session as in
  GNOME (`modules/core/screen-capture.nix`):
  - Portals: niri uses GNOME's, Hyprland and Umbriel their own, Sway and
    Mango wlr. Mango's module misspells the Screenshot key ("ScreenShot") and
    doesn't enable the wlr portal service; both fixed. The wlr portal picks a
    monitor with slurp, the only chooser on its fixed PATH.
  - GNOME's keys (Print area, Shift+Print screen, Alt+Print window,
    Ctrl+Shift+Alt+R record) are data in `my.sessionKeybinds`, rendered per
    compositor by `modules/lib/keybinds.nix`: Sway (`/etc/sway/config.d`),
    Mango (`/etc/mango/config.conf`, sourcing the stock config), Umbriel
    (`/etc/xdg/umbriel/config.toml`, including the stock config), niri and
    Hyprland (Home Manager; Hyprland's `hyprland.lua` runs the stock config
    with `dofile` and keeps Dux's `require("dms.outputs")`). niri keeps its own
    screenshot UI. Mango matches the key after modifiers apply, so Alt+Print
    is `Sys_Req` there.
  - `screen-capture` (grim, slurp, wf-recorder, wl-clipboard) saves to
    `~/Pictures/Screenshots` and `~/Videos/Screencasts` with GNOME's names.

## Extension (2026-11-29): locking; GDM back for GNOME

- GDM is the login screen again when the main desktop is GNOME: GNOME Shell
  only enables its lock screen when GDM is running (`LoginManager.canLock()`
  asks GDM for its version) and unlocks through GDM. With the Dux greeter,
  GNOME couldn't lock at all. The shell's greeter still replaces Plasma's and
  COSMIC's login screens.
- Super+Alt+L locks every extra session (a `my.sessionKeybinds` entry): Dux's
  lock screen, Noctalia's, or swaylock without a shell. All five compositors
  support ext-session-lock (checked nested with `swaylock -f`), and the PAM
  stacks of all three lock screens load and check passwords.
- Lock before suspend: Dux defaults it off, so `/etc/dms/cli-policy.json`
  pins `lockBeforeSuspend`; Noctalia does it by default; without a shell, a
  `swayidle -w before-sleep 'swaylock -f'` user service does it.

## Left to the builder

- Exact wiring of the Noctalia unit for multiple sessions (the nixpkgs
  `programs.noctalia.systemd.target` takes one target; extend `wantedBy` /
  `after` / `partOf` for the rest).
- Whether niri's companions go in `environment.systemPackages` or Home
  Manager; system level matches how the compositors themselves are installed.
