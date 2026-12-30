# Ollama local LLM runtime, native NixOS service with CUDA.
#
# Listens on all interfaces so other machines on the LAN (e.g. Open WebUI on
# the ZimaOS server) can reach the API at http://<this-host>:<port>.
# Models are stored under /var/lib/ollama (managed by systemd StateDirectory).
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.husky.services.ollama;
in {
  options.husky.services.ollama = {
    enable = lib.mkEnableOption "Ollama local LLM server (CUDA)";

    port = lib.mkOption {
      type = lib.types.port;
      default = 11434;
      description = "Port for the Ollama HTTP API.";
    };

    host = lib.mkOption {
      type = lib.types.str;
      default = "0.0.0.0";
      description = "Address to bind. Use 127.0.0.1 to keep it local-only.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      inherit (cfg) host port;
      openFirewall = true;
    };
  };
}
