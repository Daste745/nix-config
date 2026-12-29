{ flake, ... }: {
  "util.nix" = flake.inputs;
  "pkgs/default.nix" = flake.inputs;
}
