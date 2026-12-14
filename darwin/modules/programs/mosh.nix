# Darwin version of `programs.mosh` from nixpkgs
# https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/programs/mosh.nix
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.options) mkEnableOption mkPackageOption;
  inherit (lib.modules) mkIf;
  cfg = config.programs.mosh;
in
{
  options.programs.mosh = {
    enable = mkEnableOption "mosh";
    package = mkPackageOption pkgs "mosh" { };
    # NOTE: `openFirewall` and `withUtempter` are not supported on Darwin
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
  };
}
