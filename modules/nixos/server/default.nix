{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.husky.server;
in {
  options.husky.server.enable = lib.mkEnableOption "headless server baseline";

  config = lib.mkIf cfg.enable {
    environment.enableAllTerminfo = true;

    # Keep twice as long as the desktop: the Pi is rebuilt far less often.
    programs.nh.clean.extraArgs = "--keep-since 14d --keep 5";

    services.journald.extraConfig = ''
      SystemMaxUse=500M
    '';

    console.keyMap = "us";

    users.users.jampyvi.extraGroups = ["docker"];

    environment.systemPackages = with pkgs; [
      # tools/etc
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      autojump
      compose2nix
      curl
      dig
      eza
      fastfetch
      ffmpeg
      file
      git
      htop
      jq
      lazydocker
      oh-my-zsh
      parted
      pciutils
      screen
      smartmontools
      starship
      tree
      usbutils
      vim
      wget
      whois
    ];

    environment.shellAliases = {
      spf = "superfile";
    };

    virtualisation.docker = {
      enable = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
      };
    };
  };
}
