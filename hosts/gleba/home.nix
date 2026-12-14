{
  inputs,
  username,
  lib,
  ...
}:
let
  inherit (lib.modules) mkForce;
in
{
  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";
  };

  imports = [
    inputs.agenix.homeManagerModules.default
    inputs.nix-index-database.homeModules.nix-index
    ../../assets
    ../../home
  ];

  services.syncthing.enable = mkForce false;
}
