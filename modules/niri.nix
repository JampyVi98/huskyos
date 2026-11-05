{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.workstation.niri;
in {
  imports = [
    inputs.noctalia-greeter.nixosModules.default
  ];

  options.workstation.niri = {
    enable = lib.mkEnableOption "Niri-based workstation environment with Noctalia Shell";
    autoLogin = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to automatically log in to Niri on boot without showing the greeter";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;

    qt = {
      enable = true;
    };

    environment.systemPackages = with pkgs; [
      inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
      xwayland-satellite
      swayimg
      rose-pine-cursor
      papirus-icon-theme
      cosmic-files
      fuzzel
      gpu-screen-recorder
      wl-clipboard
      libsForQt5.qt5ct
      mpvpaper
    ];

    services.displayManager = {
      sddm = {
        enable = lib.mkDefault false;
        wayland = {
          enable = true;
        };
        settings = {
          Theme = {
            CursorTheme = "BreezeX-RosePine-Linux";
          };
        };
      };
      defaultSession = "niri";
    };

    services.displayManager.noctalia-greeter = {
      enable = lib.mkDefault true;
    };

    security.pam.services.greetd.fprintAuth = false;

    services.greetd.settings.initial_session = lib.mkIf cfg.autoLogin {
      command = "${config.programs.niri.package}/bin/niri-session";
      user = "jampyvi";
    };


    systemd.services.display-manager.environment = {
      KWIN_FORCE_SW_CURSOR = "1";
      KWIN_DRM_NO_AMS = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
      XCURSOR_THEME = "BreezeX-RosePine-Linux";
    };
  };
}
