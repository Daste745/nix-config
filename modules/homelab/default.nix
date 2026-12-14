{ lib, ... }:
let
  inherit (lib.options) mkOption;
in
{
  options.homelab = {
    # NOTE: `services.<name>` is reserved to service-defined options
    dashboard.services = mkOption {
      default = { };
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            title = mkOption {
              type = lib.types.str;
              description = "Dashboard title";
              example = "Immich";
            };
            description = mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Dashboard description";
              example = "Photo library";
            };
            category = mkOption {
              type = lib.types.str;
              description = "Dashboard category";
              example = "Media";
            };
            icon = mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Dashboard icon";
              example = "di:immich";
            };
            url = mkOption {
              type = lib.types.str;
              description = "Service URL";
              example = "immich.domain.com";
            };
            protocol = mkOption {
              type = lib.types.str;
              default = "https";
              description = "Service protocol";
              example = "https";
            };
            check = {
              allow-insecure = mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether to ignore invalid/self-signed certificates";
              };
            };
          };
        }
      );
    };
  };

  imports = [
    ./services
    ./proxy.nix
  ];
}

# References:
# https://git.poz.pet/poz/niksos/src/branch/main/hosts/szparag/services/immich.nix
# https://git.notthebe.ee/notthebee/nix-config/src/branch/main/modules/homelab/services/jellyfin/default.nix
# https://git.notthebe.ee/notthebee/nix-config/src/branch/main/modules/homelab/services/homepage/default.nix
#
# Docs:
# https://ryantm.github.io/nixpkgs/functions/library/options/
# https://nlewo.github.io/nixos-manual-sphinx/development/option-types.xml.html
