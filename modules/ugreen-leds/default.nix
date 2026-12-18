{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.ugreen.leds;
  ugreen-led-kmod = config.boot.kernelPackages.callPackage ../../pkgs/ugreen-led-kmod { };
in
{
  imports = [ ./options.nix ];

  config = lib.mkIf (cfg.enable) {
    boot = {
      extraModulePackages = [
        ugreen-led-kmod
      ];
      kernelModules = [
        "led-ugreen"
        "ledtrig-netdev" # Network activity
        "ledtrig-oneshot" # Disk activity
      ];
    };

    hardware.i2c.enable = true;

    environment = {
      etc."ugreen-leds.conf" = import ./ugreen-leds.conf.nix {
        inherit lib pkgs cfg;
      };
      systemPackages = [
        pkgs.i2c-tools
        pkgs.ugreen-leds
      ];
    };

    systemd.services = {
      ugreen-diskiomon = {
        enable = true;
        unitConfig = {
          Description = "UGREEN LEDs daemon for monitoring diskio and blinking corresponding LEDs";
          After = [ "ugreen-probe-leds.service" ];
          Requires = [ "ugreen-probe-leds.service" ];
        };
        serviceConfig = {
          ExecStart = "${lib.getExe' pkgs.ugreen-leds "ugreen-diskomon"}";
          StandardOutput = "journal";
        };
        wantedBy = [ "multi-user.target" ];
      };

      ugreen-netdevmon-multi = {
        enable = true;
        unitConfig = {
          Description = "UGREEN LEDs daemon for monitoring multiple network interfaces";
          After = [
            "ugreen-probe-leds.service"
            "network-online.target"
          ];
          Requires = [ "ugreen-probe-leds.service" ];
          Wants = [ "network-online.target" ];
        };
        serviceConfig = {
          ExecStart = "${lib.getExe' pkgs.ugreen-leds "ugreen-netdevmon-multi"}";
          Restart = "on-failure";
          RestartSec = "10s";
          StandardOutput = "journal";
        };
        wantedBy = [ "multi-user.target" ];
      };

      "ugreen-netdevmon@${cfg.network.interface}" = {
        enable = true;
        unitConfig = {
          Description = "UGREEN LEDs daemon for monitoring netio (of %i) and blinking corresponding LEDs";
          After = [ "ugreen-probe-leds.service" ];
          Requires = [ "ugreen-probe-leds.service" ];
        };
        serviceConfig = {
          ExecStart = "${lib.getExe' pkgs.ugreen-leds "ugreen-netdevmon"} %i";
          StandardOutput = "journal";
        };
        wantedBy = [ "multi-user.target" ];
      };

      ugreen-power-led = {
        enable = true;
        unitConfig = {
          Description = "UGREEN LEDs daemon for configuring power LED";
          After = [ "ugreen-probe-leds.service" ];
          Requires = [ "ugreen-probe-leds.service" ];
        };
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${lib.getExe' pkgs.ugreen-leds "ugreen-power-led"}";
          RemainAfterExit = true;
          StandardOutput = "journal";
        };
        wantedBy = [ "multi-user.target" ];
      };

      ugreen-probe-leds = {
        enable = true;
        unitConfig = {
          Description = "UGREEN LED initial hardware probing service";
          After = [ "systemd-modules-load.service" ];
          Requires = [ "systemd-modules-load.service" ];
        };
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${lib.getExe' pkgs.ugreen-leds "ugreen-probe-leds"}";
          RemainAfterExit = true;
          StandardOutput = "journal";
        };
        wantedBy = [ "multi-user.target" ];
      };
    };
  };
}
