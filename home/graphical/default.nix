{ lib, ... }:
let
  inherit (lib.options) mkEnableOption;
in
{
  options.graphical = {
    enable = mkEnableOption "graphical environment modules";
  };

  imports = [
    ./alacritty.nix
    ./ghostty.nix
    ./ideavim.nix
  ];
}
