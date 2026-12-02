{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.workstation.ryoku;

  # SDDM lists every .desktop under the directory it is pointed at. Ryoku
  # registers its three session wrappers and the compositor modules register
  # Niri and Hyprland, so the greeter offers five entries for one desktop.
  # Point SDDM at a directory that only carries the Ryoku Niri session, which
  # is the one that materializes the desktop config before starting niri.
  ryokuNiriSession =
    lib.findFirst
    (p: lib.elem "ryoku-niri" (p.providedSessions or []))
    (throw "workstation.ryoku: services.displayManager.sessionPackages has no package providing the ryoku-niri session")
    config.services.displayManager.sessionPackages;

  sddmSessionDir = pkgs.runCommandLocal "sddm-ryoku-niri-sessions" {} ''
    mkdir -p "$out/share/wayland-sessions"
    ln -s ${ryokuNiriSession}/share/wayland-sessions/*.desktop "$out/share/wayland-sessions/"
  '';
in {
  imports = [
    inputs.ryoku.nixosModules.default
  ];

  options.workstation.ryoku = {
    enable = lib.mkEnableOption "Ryoku desktop environment";
  };

  config = lib.mkIf cfg.enable {
    programs.ryoku = {
      enable = true;
      updateFlake = "/home/jampyvi/nixos";
      upstreamPackages.enable = false;
      binaryCache.enable = true;
      # Preselects ryoku-niri at the greeter and tells the Hub which
      # compositor this host runs.
      defaultCompositor = "niri";
      browser = null;
      shell = "zsh";
    };

    qt.enable = true;

    environment.systemPackages = with pkgs; [
      cosmic-files # default file manager (see home xdg.mimeApps)
      papirus-icon-theme
      rose-pine-cursor # cursor theme used by the SDDM greeter
    ];

    services.displayManager.sddm.settings.Wayland.SessionDir = "${sddmSessionDir}/share/wayland-sessions";
  };
}
