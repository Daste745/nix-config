{ config, lib, ... }:
let
  inherit (lib.options) mkOption;
  inherit (lib.lists) optionals;
  inherit (lib.strings) concatStringsSep;
  cfg = config.services.gpg-agent;
in
{
  options.services.gpg-agent = {
    pinentryProgramPath = mkOption {
      default = null;
      type = lib.types.nullOr lib.types.path;
      description = ''
        Custom path to the pinentry program used by gpg-agent.
        On WSL, this is usually located in
        "/mnt/c/Program Files (x86)/Gpg4win/bin/pinentry.exe".
      '';
    };
  };

  config =
    let
      extraConfigParts = optionals (cfg.pinentryProgramPath != null) [
        "pinentry-program = ${cfg.pinentryProgramPath}\n"
      ];
    in
    {
      services.gpg-agent = {
        enable = true;
        enableFishIntegration = true;
        extraConfig = concatStringsSep "\n" extraConfigParts;
      };
    };
}
