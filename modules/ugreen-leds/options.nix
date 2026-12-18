{
  lib,
  ...
}:
let
  uint8 = lib.mkOptionType {
    name = "uint8";
    description = "An unsigned 8-bit integer (1–255).";
    check = n: lib.isInt n && n >= 1 && n <= 255;
    merge = lib.mergeOneOption;
  };
in
{
  options.ugreen.leds = {
    enable = lib.mkEnableOption "UGreen LED controller module";

    disk = {
      serials = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "List of disk serial numbers, in order, starting from disk 1 - #.";
        example = [
          "S987F2K" # Disk 1
          "29SDVS3" # Disk 2
          "..."
        ];
      };

      brightness = lib.mkOption {
        type = uint8;
        default = 255;
        description = "The brightness of the disk LEDs, measured from 1 (dim) - 255 (full). The default is 255.";
        example = 128;
      };

      colors = {
        health = lib.mkOption {
          type = lib.types.str;
          default = "255 255 255";
          description = "The color of a healthy disk. The default color is white \"255 255 255\" in RGB.";
        };

        unavail = lib.mkOption {
          type = lib.types.str;
          default = "255 0 0";
          description = "The color of an unavailable disk. The default color is red \"255 0 0\" in RGB.";
        };

        standby = lib.mkOption {
          type = lib.types.str;
          default = "0 0 255";
          description = "The color of a disk in standby mode. The default color is blue \"0 0 255\" in RGB.";
        };

        smart = {
          enable =
            lib.mkEnableOption "Whether to enable checking the disk health via smartctl. The default is true."
            // {
              default = true;
            };

          fail = lib.mkOption {
            type = lib.types.str;
            default = "255 0 0";
            description = "The color of a disk with unhealthy smart info. The default color is red \"255 0 0\" in RGB.";
          };
        };

        zpool = {
          enable = lib.mkEnableOption "checking the zpool health. The default is false";

          fail = lib.mkOption {
            type = lib.types.str;
            default = "255 0 0";
            description = "The color of a failed zpool disk. The default color is red \"255 0 0\" in RGB.";
          };
        };
      };
    };

    network = {
      interface = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "The name of the network interface to monitor for controlling the network LED.";
        example = "enp2s0";
      };

      brightness = lib.mkOption {
        type = uint8;
        default = 255;
        description = "The brightness of the network LED, measured from 1 (dim) - 255 (full). The default is 255.";
        example = 128;
      };

      colors = {
        normal = lib.mkOption {
          type = lib.types.str;
          default = "255 165 0";
          description = "The color of the network LED under the normal state (when checking the link speed is disabled). The default color is orange \"255 165 0\" in RGB.";
        };

        link = {
          enable = lib.mkEnableOption "monitoring the link speed. The default is false";

          m100 = lib.mkOption {
            type = lib.types.str;
            default = "0 255 0";
            description = "The color of the network LED when using a link speed of 100. The default color is green \"0 255 0\" in RGB.";
          };

          g1000 = lib.mkOption {
            type = lib.types.str;
            default = "0 0 255";
            description = "The color of the network LED when using a link speed of 1000. The default color is blue \"0 0 255\" in RGB.";
          };

          g2500 = lib.mkOption {
            type = lib.types.str;
            default = "255 255 0";
            description = "The color of the network LED when using a link speed of 2500. The default color is yellow \"255 255 0\" in RGB.";
          };

          g10000 = lib.mkOption {
            type = lib.types.str;
            default = "255 255 255";
            description = "The color of the network LED when using a link speed of 10000. The default color is white \"255 255 255\" in RGB.";
          };
        };

        gateway = {
          enable = lib.mkEnableOption "monitoring the gateway connectivity. The default is false";

          unreachable = lib.mkOption {
            type = lib.types.str;
            default = "255 0 0";
            description = "The color of the network LED when unable to ping the gateway. The default color is red \"255 0 0\" in RGB.";
          };
        };
      };
    };

    power = {
      brightness = lib.mkOption {
        type = uint8;
        default = 255;
        description = "The brightness of the power LED, measured from 1 (dim) - 255 (full). The default is 255.";
        example = 128;
      };

      color = lib.mkOption {
        type = lib.types.str;
        default = "255 255 255";
        description = "The color of the power LED. The default color is white \"255 255 255\" in RGB.";
      };
    };
  };
}
