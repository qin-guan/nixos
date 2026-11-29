# Alternative Sessions Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove Hyprland and add config-selected extra login sessions (niri, Umbriel) plus an optional shell (Noctalia) for them, all at upstream defaults.

**Architecture:** A new `modules/core/sessions.nix` defines `my.sessions` and `my.shell` and drives the nixpkgs modules `programs.niri`, `programs.umbriel` and `programs.noctalia`. `modules/core/desktop.nix` loses Hyprland and pins the login default to the `my.desktop` session.

**Tech Stack:** NixOS modules (nixos-unstable, niri 26.04, umbriel 0-unstable-2026-11-18, noctalia 5.6.0), flakes.

**Spec:** `docs/superpowers/specs/2026-11-27-alt-sessions-design.md`

## Global Constraints

- nixpkgs modules and packages only; no new flake inputs or caches.
- No compositor or shell configuration (no Home Manager `settings`, no rebinding).
- `services.displayManager.defaultSession` follows `my.desktop`: `"gnome"`, `"plasma"`, `"cosmic"`.
- Noctalia never starts in a GNOME/Plasma/COSMIC session.
- New files must be `git add -N`'d before flake evaluation. Do not commit; the user commits.

## Review Focus

1. `my.shell = "noctalia"` with `my.sessions = [ ]` → evaluation fails with a clear assertion, not a silently idle shell.
2. Noctalia's user unit is never `wantedBy` `graphical-session.target` (GNOME reaches that target too).
3. `my.sessions = [ "niri" ]` alone → `security.pam.services.swaylock` still exists (Umbriel's module normally adds it), and Noctalia is wanted only by `niri.service`.
4. niri with `my.shell = null` installs waybar; with `my.shell = "noctalia"` it doesn't.
5. `my.desktop = "plasma"` or `"cosmic"` → `defaultSession` is that desktop's session and the config evaluates.

---

## Test harness

All checks evaluate the `qins-nixos` config with an override module. Save as
`$SCRATCH/ev.sh` (`$SCRATCH` = this session's scratchpad), `chmod +x`:

```bash
#!/usr/bin/env bash
# usage: ev.sh '<override module attrset>' '<nix expr over c = config, l = lib>'
cd /mnt/SanDisk/Projects/github/qin-guan/nixos
nix eval --json --impure --expr "
  let f = builtins.getFlake (toString ./.); l = f.inputs.nixpkgs.lib;
      sys = f.nixosConfigurations.qins-nixos.extendModules { modules = [ ($1) ]; };
      c = sys.config;
      names = map (p: p.pname or p.name) c.environment.systemPackages;
  in $2"
```

---

### Task 1: Remove Hyprland, pin the default session

**Files:**
- Modify: `modules/core/desktop.nix` (drop the Hyprland lines in the shared block; add `defaultSession` in each desktop's `mkIf`)

**Interfaces:**
- Produces: `services.displayManager.defaultSession` set at normal priority, so niri's `mkDefault "niri"` (Task 2) loses.

- [ ] **Step 1: Run the failing checks**

`$SCRATCH/ev.sh '{}' '{ hypr = c.programs.hyprland.enable; ds = c.services.displayManager.defaultSession; }'`
Expected now: `{"ds":null,"hypr":true}`

- [ ] **Step 2: Edit `modules/core/desktop.nix`**

Remove the comment and `programs.hyprland.enable = true;`. Add `services.displayManager.defaultSession = "gnome";` / `"plasma";` / `"cosmic";` inside the matching `lib.mkIf (desktop == …)` blocks.

- [ ] **Step 3: Re-run the checks**

Step 1 command → `{"ds":"gnome","hypr":false}`.
`$SCRATCH/ev.sh '{ my.desktop = l.mkForce "plasma"; }' 'c.services.displayManager.defaultSession'` → `"plasma"`; same for `"cosmic"` → `"cosmic"`.
`$SCRATCH/ev.sh '{}' 'l.any (l.hasInfix "hyprland") (map (p: p.name) c.services.displayManager.sessionPackages)'` → `false`.

---

### Task 2: `my.sessions` (niri, Umbriel)

**Files:**
- Create: `modules/core/sessions.nix`
- Modify: `modules/core/default.nix` (import `./sessions.nix` after `./desktop.nix`)

**Interfaces:**
- Consumes: Task 1's `defaultSession`.
- Produces: option `my.sessions : listOf (enum [ "niri" "umbriel" ])`, default `[ ]`; option `my.shell : nullOr (enum [ "noctalia" ])`, default `null` (declared here, used in Task 3; niri's waybar depends on it).

- [ ] **Step 1: Run the failing check**

`$SCRATCH/ev.sh '{ my.sessions = [ "niri" "umbriel" ]; }' 'true'`
Expected: error, option `my.sessions` does not exist.

- [ ] **Step 2: Create `modules/core/sessions.nix`**

Declare both options (descriptions: what each does, that sessions appear at the login screen, that configs stay at upstream defaults). Config, merged with `lib.mkMerge`:
- `"niri" ∈ my.sessions`: `programs.niri.enable = true;` systemPackages `alacritty fuzzel swaylock playerctl brightnessctl xwayland-satellite`, plus `waybar` when `my.shell == null`; `security.pam.services.swaylock = { };`. Comment each package with the stock niri binding that calls it (Mod+T, Mod+D, Super+Alt+L, media keys, brightness keys, X11 apps, spawn-at-startup).
- `"umbriel" ∈ my.sessions`: `programs.umbriel.enable = true;` systemPackages `kitty` (stock Mod+Return).

- [ ] **Step 3: Run the checks** (after `git add -N modules/core/sessions.nix`)

`$SCRATCH/ev.sh '{ my.sessions = [ "niri" "umbriel" ]; }' '{ s = map (p: p.pname or p.name) c.services.displayManager.sessionPackages; ds = c.services.displayManager.defaultSession; pkgs = l.filter (n: l.elem n names) [ "kitty" "alacritty" "fuzzel" "swaylock" "playerctl" "brightnessctl" "xwayland-satellite" "waybar" ]; }'`
Expected: `s` contains `niri` and `umbriel`; `ds = "gnome"`; `pkgs` lists all eight (shell is null here).
`$SCRATCH/ev.sh '{ my.sessions = [ "niri" ]; }' 'c.security.pam.services ? swaylock'` → `true`.
`$SCRATCH/ev.sh '{}' 'map (p: p.pname or p.name) c.services.displayManager.sessionPackages'` → GNOME only (sessions default to `[ ]`).

---

### Task 3: `my.shell` (Noctalia) and host selection

**Files:**
- Modify: `modules/core/sessions.nix`
- Modify: `hosts/qins-nixos/default.nix` (after `my.gnome.tiling`: `my.sessions = [ "niri" "umbriel" ];` and `my.shell = "noctalia";`, with a one-line comment listing the choices)

**Interfaces:**
- Consumes: `my.sessions`, `my.shell` from Task 2.

- [ ] **Step 1: Run the failing check**

`$SCRATCH/ev.sh '{ my.sessions = [ "niri" "umbriel" ]; my.shell = "noctalia"; }' 'c.systemd.user.services ? noctalia'`
Expected: `false`.

- [ ] **Step 2: Implement in `modules/core/sessions.nix`**

When `my.shell == "noctalia"`:
- Assertion: `my.sessions != [ ]`, message saying a shell needs at least one entry in `my.sessions`.
- `programs.noctalia = { enable = true; recommendedServices.enable = true; systemd.enable = true; systemd.target = <first wantedBy unit>; };`
- Per selected session, mirroring upstream `share/noctalia/assets/noctalia.service`: niri → wantedBy/partOf `niri.service`, after `niri.service`; umbriel → wantedBy/partOf `umbriel-session.target`, after `umbriel.service`. Append all of them to `systemd.user.services.noctalia.{wantedBy,partOf,after}` (the module's single `target` covers only one).
- Guard the `systemd.target` value so evaluation with `my.sessions = [ ]` reaches the assertion instead of failing on `lib.head [ ]`.

- [ ] **Step 3: Run the checks**

`$SCRATCH/ev.sh '{ my.sessions = l.mkForce [ "niri" "umbriel" ]; my.shell = l.mkForce "noctalia"; }' '{ inherit (c.systemd.user.services.noctalia) wantedBy after; waybar = l.elem "waybar" names; noct = l.elem "noctalia" names; }'`
Expected: `wantedBy` ⊇ `["niri.service" "umbriel-session.target"]` and no `graphical-session.target`; `after` ⊇ `["niri.service" "umbriel.service"]`; `waybar = false`; `noct = true`.
`$SCRATCH/ev.sh '{ my.sessions = l.mkForce [ "niri" ]; my.shell = l.mkForce "noctalia"; }' 'c.systemd.user.services.noctalia.wantedBy'` → only `niri.service`.
`$SCRATCH/ev.sh '{ my.sessions = l.mkForce [ ]; my.shell = l.mkForce "noctalia"; }' 'c.system.build.toplevel.drvPath'` → fails with the assertion message.
`$SCRATCH/ev.sh '{}' '{ inherit (c.my) sessions shell; }'` → host values `["niri","umbriel"]`, `"noctalia"`.

- [ ] **Step 4: Build the system**

`nix build --no-link --print-out-paths .#nixosConfigurations.qins-nixos.config.system.build.toplevel`
Expected: a `nixos-system-qins-nixos-…` store path, no errors.

---

## Extension (2026-11-28): Hyprland, Mango, Sway, labwc, Miracle WM, Dux

Spec section: "Extension (2026-11-28)". Tasks 1–3 are done. Tests are the exit-coded scripts in the scratchpad (`check.sh`, `check-fails.sh`, `test-task{1..5}.sh`, `test-all.sh`, `test-final.sh`).

Review Focus (extension):
1. Selecting Hyprland must not drop GNOME's or Hyprland's portal config (both `configPackages` at normal priority).
2. A shell is never `wantedBy` `graphical-session.target`, for either `noctalia.service` or `dms.service` (Dux's module default targets it).
3. Each session's apps install when that session is selected alone (e.g. `[ "miracle-wm" ]` → kitty), not only when a sibling session happens to pull them in.
4. labwc's session target is actually started: `/etc/xdg/labwc/autostart` exists and starts `labwc-session.target`.
5. `my.shell = "dux"` with `my.sessions = [ ]` fails with the same clear assertion as Noctalia.

### Task 4: More sessions

**Files:** Modify `modules/core/sessions.nix`.

**Interfaces:** Produces `my.sessions` enum `[ "niri" "umbriel" "hyprland" "mango" "sway" "labwc" "miracle-wm" ]`.

- [ ] **Step 1: Write `test-task4.sh` and run it (expect FAIL: enum values missing)**
  Checks, each with only that session selected and `my.shell = null`:
  - session listed: `l.any (p: l.hasInfix "<name>" p.name) c.services.displayManager.sessionPackages` for hyprland, mango, sway, labwc, miracle-wm.
  - apps: hyprland → `kitty dolphin hyprlauncher`; mango → `foot rofi`; sway → `foot wmenu swaylock`; labwc → `foot pulseaudio brightnessctl`; miracle-wm → `kitty`.
  - session targets installed: `map (p: p.pname or p.name) c.systemd.packages` contains `hyprland`, `mango`, `labwc`, `miracle-wm` respectively.
  - portal: `[ "hyprland" ]` → `configPackages` names contain both `hyprland` and `gnome-session`.
  - labwc: `l.hasInfix "labwc-session.target" c.environment.etc."xdg/labwc/autostart".text`.
- [ ] **Step 2: Implement** one `lib.mkIf (has "<name>")` block per session in `sessions.nix` with the module enable, `systemd.packages` (Hyprland, Mango, labwc, Miracle WM), the apps above, Hyprland's `xdg.portal.configPackages = [ config.programs.hyprland.package ]`, and labwc's `environment.etc."xdg/labwc/autostart".text = "systemctl --user --no-block start labwc-session.target\n"`. Comment each app with the stock binding that calls it.
- [ ] **Step 3: Run `test-task4.sh` and `test-1-2.sh`** → all PASS.

### Task 5: Dux shell, hooks for every session, host selection

**Files:** Modify `modules/core/sessions.nix`, `hosts/qins-nixos/default.nix`.

**Interfaces:** Consumes Task 4's enum. Produces `my.shell` enum `[ "noctalia" "dux" ]`.

- [ ] **Step 1: Write `test-task5.sh` and run it (expect FAIL)**
  - host: `c.my.sessions == [ "niri" "umbriel" "hyprland" "mango" "sway" "labwc" "miracle-wm" ]`.
  - noctalia (host sessions): `wantedBy` ⊇ `niri.service umbriel-session.target hyprland-session.target mango-session.target sway-session.target labwc-session.target miracle-wm-session.target`, no `graphical-session.target`.
  - dux (host sessions, `my.shell = l.mkForce "dux"`): `c.systemd.user.services.dms.wantedBy` ⊇ the same seven, no `graphical-session.target`; `!(c.systemd.user.services ? noctalia)`.
  - dux + `[ ]` → `check-fails` on `toplevel.drvPath` matching `needs at least one session`.
- [ ] **Step 2: Implement**: rename the hook table to cover all seven sessions (service-based niri/Umbriel keep `after`; target-based ones only need `wantedBy`); make the assertion generic over `my.shell`; Dux block: `programs.dux-shell.enable = true;` and `systemd.user.services.dms.wantedBy = lib.mkForce <hooks>` plus `after`. Host: list all seven sessions.
- [ ] **Step 3: Run `test-final.sh`** (all task scripts + system build) → all PASS, store path printed.
