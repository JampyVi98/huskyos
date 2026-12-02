{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.workstation.ryoku;
in {
  imports = [
    inputs.ryoku.nixosModules.default
  ];

  options.workstation.ryoku = {
    enable = lib.mkEnableOption "Ryoku desktop environment on Hyprland";
  };

  config = lib.mkIf cfg.enable {
    programs.ryoku = {
      enable = true;
      updateFlake = "/home/jampyvi/nixos";
      upstreamPackages.enable = false;
      binaryCache.enable = true;
      defaultCompositor = "hyprland";
      browser = null;
      shell = "zsh";
    };
  };
}
