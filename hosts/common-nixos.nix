{
  system = {
    disableInstallerTools = true;
    tools.nixos-version.enable = true;
  };

  programs.nano.enable = false;

  # Disable the default command-not-found handler in favour of `programs.nix-index`
  programs.command-not-found.enable = false;
}
