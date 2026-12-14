{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  inherit (lib.modules) mkIf;
in
{
  # NOTE: ssh-agent doesn't work on darwin
  services.ssh-agent = mkIf isLinux {
    enable = true;
  };
}
