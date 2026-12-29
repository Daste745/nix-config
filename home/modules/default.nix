{ inputs, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) system;
in
{
  home.packages = with pkgs; [
    killall
    file
    tree
    unzip
    wget
    curl
    xh
    htop
    microfetch
    dust
    fzf
    jq
    gnupg
    tokei
    ripgrep
    hyperfine
    xdg-utils
    nixd
    nil
    inputs.nib.packages.${system}.default
    nixfmt
    nixfmt-tree
    inputs.rom.packages.${system}.default
    gh
    nix-tree
    comma
    dix
  ];

  programs.home-manager.enable = true;

  programs.zoxide.enable = true;
  programs.fzf.enable = true;
  programs.nix-index.enable = true;

  imports = [
    ./fish
    ./git
    ./zed
    ./atuin.nix
    ./btop.nix
    ./ssh.nix
    ./starship.nix
    ./tmux.nix
    ./vim.nix
    ./wakatime.nix
  ];
}
