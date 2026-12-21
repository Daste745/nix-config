{ pkgs }:
let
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
in
pkgs.linkFarm "grafana-dashboards" [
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
  {
    name = "caddy-hosts.json";
    # HACK: Replace `${DS_PROMETHEUS}` placeholders with `victoriametrics`
    path = pkgs.runCommand "caddy-hosts.json" { } ''
      sed -E 's/\$\{DS_[A-Z0-9_]+\}/victoriametrics/g' ${
        grafanaDashboard {
          id = 24146;
          rev = 1;
          hash = "sha256-vw/O3bNKQ0tJwhsZKYvkMU6jeqkG+sfCtA7YT0vp3YY=";
        }
      } > $out
    '';
  }
  {
    name = "ssh.json";
    path = ./ssh.json;
  }
]
