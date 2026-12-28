inputs:
let
  username = "stefan";

  inherit (inputs)
    nixpkgs
    nix-darwin
    home-manager
    agenix
    cade
    ;

  mkCommonModules = hostname: [
    ./assets
    ./hosts/common.nix
    ./hosts/${hostname}
  ];
in
{
  mkNixosConfiguration =
    hostname:
    { extraModules }:
    nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit inputs username hostname;
      };
      modules = [
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default
        cade.nixosModules.default
        ./hosts/common-nixos.nix
      ]
      ++ (mkCommonModules hostname)
      ++ extraModules;
    };

  mkDarwinConfiguration =
    hostname:
    { extraModules }:
    nix-darwin.lib.darwinSystem {
      specialArgs = {
        inherit inputs username hostname;
      };
      modules = [
        home-manager.darwinModules.home-manager
        agenix.darwinModules.default
        cade.darwinModules.default
        ./hosts/common-darwin.nix
      ]
      ++ (import ./darwin/modules/module-list.nix)
      ++ (mkCommonModules hostname)
      ++ extraModules;
    };
}
