{ config, lib, ... }:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;
  name = "whoami";
  cfg = config.homelab.services.${name};
  domain = "whoami.kdng.net";
in
{
  options.homelab.services.${name} = {
    enable = mkEnableOption name;
  };

  config = mkIf cfg.enable {
    homelab.dashboard.services.${name} = {
      url = domain;
      title = "Whoami";
      description = "HTTP request tester";
      category = "Services";
    };

    services.whoami = {
      enable = true;
    };

    services.caddy.virtualHosts.${domain}.extraConfig = ''
      reverse_proxy * localhost:${toString config.services.whoami.port}
    '';
  };
}
