# Donetick (chores/tasks tracker) as a declarative Docker container.
#
# Managed by systemd (`docker-donetick.service`), so it comes back after every
# reboot or rebuild. Data lives in plain host directories: back up
# `${dataDir}/data/donetick.db` and `${dataDir}/config/selfhosted.yaml`.
{
  config,
  lib,
  ...
}: let
  cfg = config.husky.services.donetick;
in {
  options.husky.services.donetick = {
    enable = lib.mkEnableOption "Donetick task manager via Docker container";

    port = lib.mkOption {
      type = lib.types.port;
      default = 2021;
      description = "Host port for the Donetick web UI.";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/home/jampyvi/SelfHosted/Donetick";
      description = "Host directory holding Donetick's `data/` (SQLite DB) and `config/`.";
    };

    image = lib.mkOption {
      type = lib.types.str;
      default = "donetick/donetick:latest";
      description = "Container image to run.";
    };
  };

  config = lib.mkIf cfg.enable {
    virtualisation.docker.enable = true;

    networking.firewall.allowedTCPPorts = [cfg.port];

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir}/data 0755 root root - -"
      "d ${cfg.dataDir}/config 0755 root root - -"
    ];

    virtualisation.oci-containers = {
      backend = "docker";
      containers.donetick = {
        inherit (cfg) image;
        autoStart = true;
        ports = ["${toString cfg.port}:2021"];
        environment = {
          DT_ENV = "selfhosted";
          DT_SQLITE_PATH = "/donetick-data/donetick.db";
          DT_MCP_ENABLED = "true";
          TZ = config.time.timeZone;
        };
        volumes = [
          "${cfg.dataDir}/data:/donetick-data"
          "${cfg.dataDir}/config:/config"
        ];
        extraOptions = [
          "--health-cmd=wget --no-verbose --tries=1 --spider http://localhost:2021/api/v1/health || exit 1"
          "--health-start-period=1m"
          "--health-interval=1m"
          "--health-timeout=5s"
          "--health-retries=3"
        ];
      };
    };
  };
}
