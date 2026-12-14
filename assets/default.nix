{ lib, ... }:
let
  inherit (lib.options) mkOption;
in
{
  options.assets = mkOption {
    type = lib.types.raw;
    readOnly = true;
  };

  config.assets = {
    keys = import ./keys.nix;
  };
}
