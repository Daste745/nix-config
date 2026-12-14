{
  pkgs,
  lib,
  config,
  username,
  ...
}:
let
  inherit (lib.meta) getExe getExe';
  niriSessionExe = getExe' config.programs.niri.package "niri-session";
in
{
  services.greetd = {
    enable = true;
    settings = {
      # This will be started automatically when greetd starts
      initial_session = {
        command = niriSessionExe;
        user = username;
      };
      # Fallback when the WM exits or crashes
      default_session = {
        command = "${getExe pkgs.tuigreet} --cmd ${niriSessionExe}";
        user = "greeter";
      };
    };
  };
}
