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
    path = pkgs.runCommand "nut.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
      jq '
        def panel($title): .panels[] | select(.title == $title);
        def query($legend): .targets[] | select(.legendFormat == $legend);

        # Replace hardcoded `prometheus` datasource uid with `victoriametrics`
        (.. | objects | select(.type? == "prometheus" and has("uid")) | .uid) = "victoriametrics"
        | .id = null

        # Not reported by the UPS: battery.voltage, battery.charge.warning
        | del(panel("Battery Voltage [$smoothing_interval]"))
        | del(panel("Battery Charge [$smoothing_interval]") | query("{{ups}} warning"))

        # Input Voltage -> Output Voltage, graph moved into the free slot
        | panel("Input Voltage [$smoothing_interval]").gridPos |= (.x = 12 | .y = 19)
        | (panel("Input Voltage", "Input Voltage [$smoothing_interval]")) |= (
            .targets[0].expr |= sub("input_voltage"; "output_voltage")
            | .title |= sub("Input"; "Output"))

        # Use watts reported from the UPS instead of nominal * load
        | panel("Power") |= (
            .fieldConfig.defaults.max = 330
            | .targets[0].expr = "network_ups_tools_ups_realpower{ups=\"$ups\"}")
        | panel("Power [$smoothing_interval]").targets[0].expr =
            "avg_over_time(network_ups_tools_ups_realpower{ups=\"$ups\"}[$smoothing_interval])"

        # Status Change: respect the UPS selector
        | panel("Status Change").targets[0].expr =
            "network_ups_tools_ups_status{ups=\"$ups\", flag=~\"OL|OB|LB\"}"
      ' ${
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
