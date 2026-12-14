{ lib, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  inherit (lib.modules) mkIf;
in
{
  services.skhd = mkIf isDarwin {
    enable = true;
    config = ''
      ctrl + cmd - return : open -n -a Ghostty
    '';
  };
}
