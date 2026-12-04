# OctoPrint (web UI + timelapse) with a µStreamer webcam feed.
#
# The serial port needs no extra setup: the upstream module already runs
# OctoPrint with the `dialout` group. Timelapse rendering works out of the
# box because nixpkgs patches OctoPrint with a hardcoded ffmpeg path.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.husky.services.octoprint;
in {
  options.husky.services.octoprint = {
    enable = lib.mkEnableOption "OctoPrint 3D printer controller with webcam streaming";

    port = lib.mkOption {
      type = lib.types.port;
      default = 5000;
      description = "Port for the OctoPrint web interface.";
    };

    plugins = lib.mkOption {
      type = lib.types.functionTo (lib.types.listOf lib.types.package);
      default = p:
        with p; [
          printtimegenius # better print time estimates
          bedlevelvisualizer # mesh view for the CR Touch probe
          prusaslicerthumbnails # G-code thumbnails in the file list
        ];
      defaultText = lib.literalExpression "p: with p; [ printtimegenius bedlevelvisualizer prusaslicerthumbnails ]";
      description = "OctoPrint plugins from nixpkgs (see `services.octoprint.plugins`).";
    };

    webcam = {
      enable = lib.mkEnableOption "µStreamer MJPEG webcam for live view and timelapse" // {default = true;};

      device = lib.mkOption {
        type = lib.types.str;
        default = "/dev/video0";
        description = "V4L2 device of the webcam.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "Port µStreamer listens on.";
      };

      resolution = lib.mkOption {
        type = lib.types.str;
        default = "1280x720";
        description = "Capture resolution passed to µStreamer.";
      };

      host = lib.mkOption {
        type = lib.types.str;
        default = config.networking.hostName;
        defaultText = lib.literalExpression "config.networking.hostName";
        description = ''
          Host the *browser* uses to reach the stream (live view only).
          Timelapse snapshots are fetched locally via 127.0.0.1.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      services.octoprint = {
        enable = true;
        inherit (cfg) port plugins;
        openFirewall = true;
      };
    }

    # Raspberry Pi: OctoPrint's Pi Support plugin runs `vcgencmd get_throttled`
    # to warn about undervoltage. That needs vcgencmd on the service PATH and
    # read/write access to /dev/vchiq, which the kernel creates as root:root 0600.
    (lib.mkIf pkgs.stdenv.hostPlatform.isAarch64 {
      systemd.services.octoprint.path = [pkgs.libraspberrypi];
      users.users.octoprint.extraGroups = ["video"];
      services.udev.extraRules = ''
        KERNEL=="vchiq", GROUP="video", MODE="0660"
      '';
    })

    (lib.mkIf cfg.webcam.enable {
      services.ustreamer = {
        enable = true;
        inherit (cfg.webcam) device;
        listenAddress = "0.0.0.0:${toString cfg.webcam.port}";
        extraArgs = ["--resolution=${cfg.webcam.resolution}"];
      };

      # Upstream sets DeviceAllow = [ device ], which systemd resolves to a
      # major:minor only at service start: a webcam plugged in (or enumerated
      # by a USB hub) after boot is then denied with EPERM. Allow the whole
      # V4L2 class instead so hotplug works without restarting the service.
      systemd.services.ustreamer.serviceConfig.DeviceAllow = lib.mkForce ["char-video4linux rw"];

      # Merged into OctoPrint's config.yaml on every start.
      services.octoprint.extraConfig.plugins.classicwebcam = {
        stream = "http://${cfg.webcam.host}:${toString cfg.webcam.port}/stream";
        snapshot = "http://127.0.0.1:${toString cfg.webcam.port}/snapshot";
      };

      networking.firewall.allowedTCPPorts = [cfg.webcam.port];
    })
  ]);
}
