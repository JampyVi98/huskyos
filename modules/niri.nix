{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.workstation.niri;

  # SDDM lists every .desktop under the directory it is pointed at. Ryoku
  # registers its three session wrappers and the compositor modules register
  # Niri and Hyprland, so the greeter offers five entries for one desktop.
  # Point SDDM at a directory that only carries the Ryoku Niri session, which
  # is the one that materializes the desktop config before starting niri.
  ryokuNiriSession = lib.findFirst
    (p: lib.elem "ryoku-niri" (p.providedSessions or [ ]))
    (throw "workstation.niri: services.displayManager.sessionPackages has no package providing the ryoku-niri session")
    config.services.displayManager.sessionPackages;

  sddmSessionDir = pkgs.runCommandLocal "sddm-ryoku-niri-sessions" { } ''
    mkdir -p "$out/share/wayland-sessions"
    ln -s ${ryokuNiriSession}/share/wayland-sessions/*.desktop "$out/share/wayland-sessions/"
  '';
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
          Wayland = {
            SessionDir = "${sddmSessionDir}/share/wayland-sessions";
          };
        };
      };
      defaultSession = "ryoku-niri";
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
