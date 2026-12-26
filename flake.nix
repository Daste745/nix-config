{
  description = "NixOS configuration";

  inputs = {
    # Common
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nh = {
      url = "github:nix-community/nh/v4.5.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rom = {
      url = "github:manic-systems/rom/v0.6.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nib = {
      url = "github:manic-systems/nib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cade = {
      url = "github:manic-systems/cade";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nup = {
      url = "github:daste745/nup";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dix-tui = {
      url = "github:daste745/dix-tui";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nib.follows = "nib";
    };

    # NixOS
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ulauncher = {
      url = "github:Ulauncher/Ulauncher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # WSL
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Darwin
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      inherit (lib) genAttrs getExe;
      packages = import ./pkgs inputs;
      util = import ./util.nix (
        inputs
        // {
          inherit packages;
        }
      );

      supportedSystems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      eachSystem = f: genAttrs supportedSystems (system: f (pkgsFor system));
    in
    {
      nixosConfigurations = {
        nauvis = util.mkNixosConfiguration "nauvis" {
          extraModules = [
            inputs.nixos-wsl.nixosModules.default
          ];
        };
        gleba = util.mkNixosConfiguration "gleba" {
          extraModules = [
            inputs.disko.nixosModules.disko
          ];
        };
        thinkpad = util.mkNixosConfiguration "thinkpad" {
          extraModules = [
            inputs.disko.nixosModules.disko
          ];
        };
      };

      darwinConfigurations = {
        aquilo = util.mkDarwinConfiguration "aquilo" {
          extraModules = [ ];
        };
      };

      devShells = eachSystem (pkgs: {
        review = pkgs.mkShell {
          packages = [ pkgs.nixpkgs-reviewFull ];
        };
        ci = pkgs.mkShell {
          packages = [ inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        };
      });

      apps."x86_64-linux" = {
        thinkpad-vm = {
          type = "app";
          program = getExe self.nixosConfigurations.thinkpad.config.system.build.vm;
          meta.description = "VM with the thinkpad host's configuration";
        };
      };

      templates = import ./templates;

      inherit packages;
    };
}
