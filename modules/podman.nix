{ username, pkgs, ... }:
{
  environment.systemPackages = [
    # NOTE: A little less capable than docker-compose but much smaller
    pkgs.podman-compose
  ];

  users.users.${username}.extraGroups = [ "podman" ];

  environment.sessionVariables = {
    PODMAN_COMPOSE_WARNING_LOGS = "false";
  };

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
      defaultNetwork.settings = {
        dns_enabled = true;
      };
    };
    containers.registries.settings = {
      # Resolve unqualified image names from docker.io
      unqualified-search-registries = [ "docker.io" ];
    };
  };
}
