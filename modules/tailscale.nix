{ config, ... }: {
  services.tailscale = {
    enable = true;
    extraUpFlags = [
      # TODO)) Don't add this on servers
      "--accept-routes"
    ];
  };

  networking.firewall = {
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
}
