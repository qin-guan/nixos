{
  description = "Qin Guan's NixOS and nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    paneru = {
      url = "github:karinushka/paneru";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-darwin.follows = "nix-darwin";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-flatpak = {
      url = "github:gmodena/nix-flatpak?ref=latest";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };

    ghostty = {
      url = "github:ghostty-org/ghostty";
    };

    mise = {
      url = "github:jdx/mise?ref=v2026.12.13";
    };

    flox = {
      url = "github:flox/flox";
    };

    aspire = {
      url = "github:microsoft/aspire?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      disko,
      nix-darwin,
      nix-homebrew,
      home-manager,
      plasma-manager,
      nix-flatpak,
      nix-vscode-extensions,
      llm-agents,
      ghostty,
      mise,
      flox,
      aspire,
      zen-browser,
      ...
    }:
    let
      system = "x86_64-linux";
      username = "qinguan";
      hostname = "qins-nixos";

      darwinSystem = "aarch64-darwin";
      darwinHostname = "Qins-MacBook-Pro";

      # Arguments shared by NixOS modules.
      specialArgs = {
        inherit
          inputs
          system
          username
          hostname
          nixpkgs-unstable
          home-manager
          llm-agents
          ghostty
          mise
          flox
          aspire
          zen-browser
          ;
      };
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        inherit system specialArgs;

        modules = [
          disko.nixosModules.disko
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          flox.nixosModules.flox

          {
            home-manager.sharedModules = [ plasma-manager.homeModules.plasma-manager ];
          }

          {
            nixpkgs.overlays = [
              nix-vscode-extensions.overlays.default
            ];
          }

          ./hosts/${hostname}
        ];
      };

      darwinConfigurations.${darwinHostname} = nix-darwin.lib.darwinSystem {
        specialArgs = specialArgs // {
          system = darwinSystem;
          hostname = darwinHostname;
        };

        modules = [
	      ({ ... }: {
		# Let Determinate Nix handle Nix configuration
		nix.enable = false;
	      })

          home-manager.darwinModules.home-manager
          nix-homebrew.darwinModules.nix-homebrew

          ./hosts/${darwinHostname}
        ];
      };
    };
}
