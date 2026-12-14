{
  inputs,
  username,
  lib,
  ...
}:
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

  # FIXME)) `lib.options.mkForce` doesn't exist in HM's `lib`
  #         `inherit (lib.options) mkForce` and `inherit (lib) mkForce` also don't work
  services.syncthing.enable = lib.mkForce false;
}
