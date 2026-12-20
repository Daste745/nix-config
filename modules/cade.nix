{ inputs, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) system isDarwin;
  cade = inputs.cade.packages.${system}.cade.overrideAttrs (prev: {
    # cade fails in checkPhase on MacOS
    # TODO)) Remove once https://github.com/manic-systems/cade/issues/94 is resolved
    doCheck = !isDarwin;
  });
in
{
  programs.cade = {
    enable = true;
    package = cade;
    direnvCompat = "full";
  };
}
