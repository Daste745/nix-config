{
  config,
  lib,
  ...
}:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;
  name = "victoriametrics";
  cfg = config.homelab.services.${name};
  domain = "metrics.kdng.net";
  truenas = "192.168.1.100";
  mkHosting = "100.119.199.34";
in
{
  options.homelab.services.${name} = {
    enable = mkEnableOption name;
  };

  config = mkIf cfg.enable {
    homelab.dashboard.services.${name} = {
      url = domain;
      title = "VictoriaMetrics";
      icon = "di:victoriametrics";
      description = "Time series database";
      category = "Observability";
    };

    services.victoriametrics = {
      enable = true;
      listenAddress = ":8428";
      basicAuthUsername = "admin";
      basicAuthPasswordFile = config.age.secrets.victoriametrics-password.path;
      retentionPeriod = "1"; # 1 month
      prometheusConfig = {
        global = {
          scrape_interval = "30s";
        };
        scrape_configs = [
          {
            job_name = "node";
            static_configs = [
              {
                targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.node.port}" ];
                labels.instance = config.networking.hostName;
              }
              {
                targets = [ "${truenas}:9100" ];
                labels.instance = "truenas";
              }
              {
                targets = [ "${mkHosting}:9100" ];
                labels.instance = "mk-hosting";
              }
            ];
          }
          {
            job_name = "smartctl";
            static_configs = [
              {
                targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.smartctl.port}" ];
                labels.instance = config.networking.hostName;
              }
              {
                targets = [ "${truenas}:9633" ];
                labels.instance = "truenas";
              }
            ];
          }
          {
            job_name = "nut";
            metrics_path = "/ups_metrics";
            params.ups = [ "ups" ];
            static_configs = [
              {
                targets = [ "127.0.0.1:${toString config.services.prometheus.exporters.nut.port}" ];
                labels.instance = "ups-eaton3s550";
              }
            ];
          }
          {
            job_name = "victoriametrics";
            static_configs = [
              {
                targets = [ "127.0.0.1:8428" ];
                labels.instance = config.networking.hostName;
              }
            ];
            basic_auth = {
              username = config.services.victoriametrics.basicAuthUsername;
              password_file = "/run/credentials/victoriametrics.service/basic_auth_password";
            };
            metric_relabel_configs = [
              # HACK: The VictoriaMetrics Grafana dashboard expects `version` labels to be prefixed with `victoria-metrics-`
              {
                source_labels = [
                  "__name__"
                  "version"
                ];
                regex = "vm_app_version;(.*)";
                target_label = "version";
                replacement = "victoria-metrics-$1";
              }
            ];
          }
          {
            job_name = "victorialogs";
            static_configs = [
              {
                targets = [ "127.0.0.1:9428" ];
                labels.instance = config.networking.hostName;
              }
            ];
            metric_relabel_configs = [
              # HACK: The VictoriaLogs Grafana dashboard expects `version` labels to be prefixed with `victoria-logs-`
              {
                source_labels = [
                  "__name__"
                  "version"
                ];
                regex = "vm_app_version;(.*)";
                target_label = "version";
                replacement = "victoria-logs-$1";
              }
            ];
          }
          {
            job_name = "caddy";
            static_configs = [
              {
                targets = [ "127.0.0.1:2019" ];
                labels.instance = config.networking.hostName;
              }
              {
                targets = [ "${mkHosting}:9180" ];
                labels.instance = "mk-hosting";
              }
            ];
          }
        ];
      };
    };

    # TODO)) Move to a separate module when needed on more hosts
    services.prometheus.exporters.node = {
      enable = true;
      listenAddress = "127.0.0.1";
      enabledCollectors = [ "systemd" ];
    };

    # TODO)) Move to a separate module when needed on more hosts
    services.prometheus.exporters.smartctl = {
      enable = true;
      listenAddress = "127.0.0.1";
      maxInterval = "300s";
    };

    # TODO)) Move to a separate module when needed on more hosts
    services.prometheus.exporters.nut = {
      enable = true;
      listenAddress = "127.0.0.1";
      nutServer = truenas;
      nutUser = "upsmon";
      passwordPath = "/run/credentials/prometheus-nut-exporter.service/password";
      nutVariables = [
        "battery.charge"
        "battery.charge.low"
        "battery.charge.warning"
        "battery.runtime"
        "output.voltage"
        "ups.load"
        "ups.power.nominal"
        "ups.realpower"
        "ups.status"
        "ups.beeper.status"
      ];
    };

    systemd.services.victoriametrics.unitConfig.RequiresMountFor = [
      "/var/lib/private/victoriametrics"
    ];

    systemd.services.prometheus-nut-exporter.serviceConfig.LoadCredential = [
      "password:${config.age.secrets.truenas-nut-password.path}"
    ];

    age.secrets = {
      victoriametrics-password = {
        file = ../../../secrets/victoriametrics-password.age;
      };
      truenas-nut-password = {
        file = ../../../secrets/truenas-nut-password.age;
      };
    };

    services.caddy.virtualHosts.${domain}.extraConfig = ''
      reverse_proxy * ${config.services.victoriametrics.listenAddress}
    '';
  };
}
