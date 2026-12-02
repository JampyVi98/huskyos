# UEFI Secure Boot through lanzaboote (keys in /var/lib/sbctl, managed with
# sbctl) and a quiet Plymouth boot.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [inputs.lanzaboote.nixosModules.lanzaboote];

  config = lib.mkIf config.husky.desktop.enable {
    boot = {
      loader = {
        systemd-boot.enable = lib.mkForce false;
        efi.canTouchEfiVariables = true;
      };
      lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        # Every generation is a full signed UKI on the ESP; cap how many stay.
        configurationLimit = 10;
      };
      kernelPackages = pkgs.linuxPackages_latest;
      kernelModules = ["uvcvideo"];
      plymouth.enable = true;
      consoleLogLevel = 0;
      kernelParams = [
        "quiet"
        "splash"
        "boot.shell_on_fail"
        "loglevel=3"
        "rd.systemd.show_status=false"
        "rd.udev.log_level=3"
        "udev.log_priority=3"
      ];
      tmp.cleanOnBoot = true;
    };

    environment.systemPackages = [pkgs.sbctl];
  };
}
