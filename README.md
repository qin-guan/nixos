# NixOS Configuration

This repository contains the NixOS and Home Manager configuration for `qins-nixos`, and the nix-darwin configuration for `Qins-MacBook-Pro`.

The macOS host is a bare skeleton in `hosts/Qins-MacBook-Pro/`: it shares `modules/core/nixpkgs.nix`, and wires up Home Manager. Homebrew itself is installed by nix-homebrew, and apps and CLIs are Homebrew casks and formulae declared in `hosts/Qins-MacBook-Pro/homebrew.nix`. Tools come from nixpkgs (`hosts/Qins-MacBook-Pro/home.nix`) only when Homebrew has no package or the tool's docs point Nix users at nixpkgs. `hosts/Qins-MacBook-Pro/shell.nix` configures zsh and the shell tools around the Homebrew binaries. The tiling window manager is picked with `my.windowManager` in `hosts/Qins-MacBook-Pro/default.nix` (`omniwm`, `rift`, `paneru`, `spaceman` or `null`); see `window-manager.nix` there. Apply it with `sudo darwin-rebuild switch --flake .` (or `just update-darwin`).

Packages normally come from stable `nixpkgs`. Packages from `nixos-unstable` are available as `pkgs.unstable`:

```nix
environment.systemPackages = [ pkgs.unstable.some-package ];
```

The unstable package set uses the same `allowUnfree` setting as stable packages. This is configured in `modules/core/nixpkgs.nix`.

Home Manager modules are in `modules/home/`, with one file per program where practical.

## Configuration Flow

Evaluation order, top to bottom:

1. `flake.nix` pins all inputs and defines `nixosConfigurations.qins-nixos` via `nixpkgs.lib.nixosSystem`.
2. `flake.nix` passes `specialArgs = { system, username, hostname, nixpkgs-unstable, home-manager; }` to every NixOS module.
3. `hosts/qins-nixos/default.nix` is the composition root. It imports host-specific files plus shared modules.
4. `modules/core/nixpkgs.nix` configures `pkgs`: sets `allowUnfree = true` and exposes `pkgs.unstable` (built from the `nixpkgs-unstable` input, reusing the stable config).
5. `hosts/qins-nixos/home-manager.nix` bridges NixOS into Home Manager: `useGlobalPkgs = true` (home reuses system `pkgs`), `users.<username>` loads `modules/home`, and `extraSpecialArgs = { system, username, hostname; }` is passed to every home module. Note: home modules get unstable packages via `pkgs.unstable`, not via `nixpkgs-unstable` directly.

```mermaid
flowchart TD
    subgraph Inputs["1. Flake inputs"]
        StableIn["nixpkgs<br/>(stable, nixos-26.05)"]
        UnstableIn["nixpkgs-unstable<br/>(nixos-unstable)"]
        ExtMods["disko, nix-flatpak,<br/>home-manager"]
        PlasmaMgr["plasma-manager<br/>(home-manager sharedModule)"]
        VscodeExt["nix-vscode-extensions<br/>(overlay)"]
    end

    subgraph Flake["2. flake.nix wiring"]
        Sys["nixosSystem<br/>qins-nixos<br/>(x86_64-linux)"]
        SpecialArgs["specialArgs<br/>system, username, hostname,<br/>nixpkgs-unstable, home-manager"]
    end

    subgraph Host["3. hosts/qins-nixos/default.nix"]
        HostFiles["host files<br/>hardware-configuration, disko,<br/>boot, networking,<br/>packages, services, users"]
        Core["modules/core/<br/>plasma, flatpak, fonts,<br/>fcitx5, virtualisation"]
        Driver["modules/drivers/<br/>nvidia-laptop.nix"]
        PkgsCfg["modules/core/nixpkgs.nix<br/>allowUnfree + pkgs.unstable"]
    end

    subgraph Home["4. Home Manager"]
        HMBridge["hosts/qins-nixos/home-manager.nix<br/>useGlobalPkgs, extraSpecialArgs"]
        HomeRoot["modules/home/default.nix<br/>username, homeDirectory"]
        Programs["per-program modules<br/>bash, git, vscode, opencode, ..."]
    end

    StableIn --> Sys
    ExtMods --> Sys
    PlasmaMgr --> Sys
    VscodeExt --> Sys
    Sys --> HostFiles
    Sys --> Core
    Sys --> Driver
    SpecialArgs --> HostFiles
    SpecialArgs --> Core
    SpecialArgs --> Driver
    SpecialArgs --> PkgsCfg
    StableIn --> PkgsCfg
    UnstableIn --> PkgsCfg
    VscodeExt --> PkgsCfg

    PkgsCfg -- "pkgs + pkgs.unstable" --> HostFiles
    PkgsCfg -- "pkgs + pkgs.unstable" --> Core
    PkgsCfg -- "pkgs + pkgs.unstable" --> Programs

    HostFiles --> HMBridge
    HMBridge --> HomeRoot
    HomeRoot --> Programs
```

Where to add things:

- System-wide package/service: `hosts/qins-nixos/packages.nix`, `services.nix`, or a new file under `modules/core/` if it should be shared across hosts.
- User program/dotfile: new file under `modules/home/` imported from `modules/home/default.nix`.
- Unstable package: use `pkgs.unstable.<name>` in either layer; no extra wiring needed.
