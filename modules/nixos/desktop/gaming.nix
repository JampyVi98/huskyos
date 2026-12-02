{
  config,
  lib,
  pkgs,
  ...
}: let
  # Heroic's bundled binaries expect an FHS layout.
  heroic = pkgs.symlinkJoin {
    name = "heroic";
    paths = [
      (pkgs.writeShellScriptBin "heroic" ''
        exec ${pkgs.steam-run}/bin/steam-run ${pkgs.heroic}/bin/heroic "$@"
      '')
      pkgs.heroic
    ];
  };
in {
  options.husky.desktop.gaming.enable = lib.mkEnableOption "Steam, Heroic and gaming tools";

  config = lib.mkIf config.husky.desktop.gaming.enable {
    programs = {
      steam.enable = true;
      gamemode.enable = true;
    };

    environment.systemPackages = with pkgs; [
      heroic
      mangohud
      protonup-qt
      steam-run
    ];
  };
}
