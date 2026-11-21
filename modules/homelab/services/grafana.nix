{
  config,
  lib,
  pkgs,
  ...
}:
let
  name = "grafana";
  cfg = config.homelab.services.${name};
  domain = "grafana.kdng.net";
  port = config.services.grafana.settings.server.http_port;

  # Consider something like this:
  # https://github.com/alarsyo/nixos-config/blob/main/pkgs/grafana-dashboards/node-exporter.nix
  # for dashboards not available via the Grafana API

  # https://grafana.com/grafana/dashboards/
  grafanaDashboard =
    {
      id,
      rev,
      hash,
    }:
    pkgs.fetchurl {
      url = "https://grafana.com/api/dashboards/${toString id}/revisions/${toString rev}/download";
      inherit hash;
    };

  dashboards = pkgs.linkFarm "grafana-dashboards" [
    {
      name = "node-exporter-full.json";
      path = grafanaDashboard {
        id = 1860;
        rev = 46;
        hash = "sha256-5Y3cXcU11MkB+U2pZIvD49Wue2946Y4YW86LKJlhzqM=";
      };
    }
    {
      name = "smartctl.json";
      # HACK: Replace `${DS_PROMETHEUS}` placeholders with `victoriametrics`
      path = pkgs.runCommand "smartctl.json" { } ''
        sed -E 's/\$\{DS_[A-Z0-9_]+\}/victoriametrics/g' ${
          grafanaDashboard {
            id = 22604;
            rev = 4;
            hash = "sha256-ah36BdFIcaprUz39hRzuYVzfp3diEBckmalMaOls5kY=";
          }
        } > $out
      '';
    }
    {
      name = "nut.json";
      # TODO)) Fix "Input Voltage", "Power", "Power [1m]", "Battery Voltage [1m]" and "Input Voltage [1m]"
      # HACK: Replace hardcoded `prometheus` datasource uid with `victoriametrics`
      path = pkgs.runCommand "nut.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
        jq '(.. | objects | select(.type? == "prometheus" and has("uid")) | .uid) = "victoriametrics"
            | .id = null' ${
              grafanaDashboard {
                id = 19308;
                rev = 4;
                hash = "sha256-t6dXRo3EWWvYZosS9VmkC/oPGoEkUNDB4DHeBAW2/AQ=";
              }
            } > $out
      '';
    }
    {
      name = "victoriametrics.json";
      path = grafanaDashboard {
        id = 10229;
        rev = 61;
        hash = "sha256-k/RFtLoTBeuLhPne9UpPBQrd9a9Pg51Z5kSz+smnwxo=";
      };
    }
    {
      name = "victorialogs.json";
      path = grafanaDashboard {
        id = 22084;
        rev = 12;
        hash = "sha256-7ZwB8CrnE8T5GXGY7rDlXFxkrJvxYclBBQbA2TwswUs=";
      };
    }
    {
      name = "caddy-standalone.json";
      # HACK: Replace `${DS_PROMETHEUS}` placeholders with `victoriametrics`
      path = pkgs.runCommand "caddy-standalone.json" { } ''
        sed -E 's/\$\{DS_[A-Z0-9_]+\}/victoriametrics/g' ${
          grafanaDashboard {
            id = 25216;
            rev = 1;
            hash = "sha256-L9B8L1J6Yu0Tdidl1E5huJKZpm7qgxjx1hZKCzaV2bY=";
          }
        } > $out
      '';
    }
  ];
in
{
  options.homelab.services.${name} = {
    enable = lib.mkEnableOption name;
  };

  config = lib.mkIf cfg.enable {
    homelab.dashboard.services.${name} = {
      url = domain;
      title = "Grafana";
      icon = "di:grafana";
      description = "Monitoring dashboard";
      category = "Observability";
    };

    services.grafana = {
      enable = true;
      settings = {
        server = {
          inherit domain;
        };
        security = {
          admin_user = "admin";
          admin_password = "$__file{${config.age.secrets.grafana-admin-password.path}}";
          secret_key = "$__file{${config.age.secrets.grafana-secret-key.path}}";
        };
        plugins = {
          preinstall_sync = [
            "victoriametrics-logs-datasource"
          ];
          disable_plugins = [
            "cloudwatch"
            "elasticsearch"
            "stackdriver"
            "influxdb"
            "jaeger"
            "mssql"
            "mysql"
            "opentsdb"
            "zipkin"
            "loki"
            "tempo"
            "grafana-azure-monitor-datasource"
            "grafana-postgresql-datasource"
            "grafana-pyroscope-datasource"
            "grafana-testdata-datasource"
            "grafana-pyroscope-app"
            "grafana-exploretraces-app"
          ];
        };
      };
      provision = {
        enable = true;
        datasources.settings = {
          apiVersion = 1;
          datasources = [
            {
              name = "VictoriaMetrics";
              uid = "victoriametrics";
              type = "prometheus";
              url = "http://127.0.0.1:8428";
              isDefault = true;
              basicAuth = true;
              basicAuthUser = config.services.victoriametrics.basicAuthUsername;
              secureJsonData = {
                basicAuthPassword = "$__file{${config.age.secrets.victoriametrics-password-grafana.path}}";
              };
            }
            {
              name = "VictoriaLogs";
              uid = "victorialogs";
              type = "victoriametrics-logs-datasource";
              url = "http://127.0.0.1:9428";
            }
          ];
        };
        dashboards.settings = {
          apiVersion = 1;
          providers = [
            {
              name = "nix";
              # Delete orphaned dashboards from this provider
              disableDeletion = false;
              allowUiUpdates = false;
              options.path = dashboards;
            }
          ];
        };
      };
    };

    systemd.services.grafana.unitConfig.RequiresMountFor = [
      "/var/lib/grafana"
    ];

    age.secrets = {
      grafana-admin-password = {
        file = ../../../secrets/grafana-admin-password.age;
        owner = "grafana";
      };
      grafana-secret-key = {
        file = ../../../secrets/grafana-secret-key.age;
        owner = "grafana";
      };
      victoriametrics-password-grafana = {
        file = ../../../secrets/victoriametrics-password.age;
        owner = "grafana";
      };
    };

    services.caddy.virtualHosts.${domain}.extraConfig = ''
      reverse_proxy * localhost:${toString port}
    '';
  };
}
