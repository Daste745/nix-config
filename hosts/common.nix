{
  inputs,
  pkgs,
  lib,
  config,
  username,
  hostname,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (config) assets;
  inherit (lib.attrsets) attrValues;
in
{
  imports = [
    ../modules/nh.nix
    ../modules/cade.nix
    ../modules/mosh.nix
    ../modules/ssh.nix
  ];

  nixpkgs.overlays = import ../overlays;

  environment.systemPackages = with pkgs; [
    gitMinimal
    inputs.agenix.packages.${system}.default
    inputs.nup.packages.${system}.default
    inputs.dix-tui.packages.${system}.default
  ];

  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  programs.nano.enable = false;
  programs.command-not-found.enable = false;

  time.timeZone = "Europe/Warsaw";

  networking.hostName = hostname;

  users.users.${username} = {
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = (attrValues assets.keys.user) ++ [ assets.keys.phone ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit
        inputs
        username
        hostname
        ;
    };
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        username
      ];
      auto-optimise-store = true;
      nix-path = [ "nixpkgs=flake:nixpkgs" ];
      use-xdg-base-directories = true;
      substituters = [
        "https://daste745.cachix.org"
      ];
      trusted-public-keys = [
        "daste745.cachix.org-1:/khK2BQJP1D6W/f64PXX9wbX7YcGelbQwopBpATigUM="
      ];
    };
    registry = {
      nixpkgs.flake = inputs.nixpkgs;
      # NOTE: This overwrites the default github:NixOS/templates input
      templates.flake = inputs.self;
    };
  };
}
