{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.husky.desktop.ryoku;

  # SDDM lists every .desktop under the directory it is pointed at. Ryoku
  # registers its three session wrappers and the compositor modules register
  # Niri and Hyprland, so the greeter offers five entries for one desktop.
  # Point SDDM at a directory that only carries the Ryoku Niri session, which
  # is the one that materializes the desktop config before starting niri.
  ryokuNiriSession =
    lib.findFirst
    (p: lib.elem "ryoku-niri" (p.providedSessions or []))
    (throw "husky.desktop.ryoku: services.displayManager.sessionPackages has no package providing the ryoku-niri session")
    config.services.displayManager.sessionPackages;

  sddmSessionDir = pkgs.runCommandLocal "sddm-ryoku-niri-sessions" {} ''
    mkdir -p "$out/share/wayland-sessions"
    ln -s ${ryokuNiriSession}/share/wayland-sessions/*.desktop "$out/share/wayland-sessions/"
  '';
in {
  imports = [
    inputs.ryoku.nixosModules.default
  ];

  options.husky.desktop.ryoku = {
    enable = lib.mkEnableOption "Ryoku desktop environment";
  };

  config = lib.mkIf cfg.enable {
    programs.ryoku = {
      enable = true;
      updateFlake = "/home/jampyvi/nixos";
      binaryCache.enable = true;
      # Preselects ryoku-niri at the greeter and tells the Hub which
      # compositor this host runs.
      defaultCompositor = "niri";
      browser = null;
      shell = "zsh";
      apps = {
        hikari.enable = true;
        ryofiles.enable = true;
        ryomanager.enable = true;
        ryoni.enable = true;
        ryoport.enable = true;
        ryotunes.enable = true;
      };
    };

    # A stale *.backup must never wedge activation. Ryoku's materialize step
    # rewrites shipped configs under ~/.config on every activation, so a
    # foreign file can reappear where Home Manager had linked its own.
    home-manager.overwriteBackup = true;

    qt.enable = true;

    environment.systemPackages = with pkgs; [
      cosmic-files # default file manager (see home xdg.mimeApps)
      papirus-icon-theme
      rose-pine-cursor # cursor theme used by the SDDM greeter
    ];

    services.displayManager.sddm.settings.Wayland.SessionDir = "${sddmSessionDir}/share/wayland-sessions";
  };
}
