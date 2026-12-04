{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ../../modules/nixos/server
    ../../modules/nixos/services
  ];

  husky = {
    server.enable = true;
    services = {
      pihole.enable = true; # DNS ad-blocker in Docker
      ssh.enable = true;
      donetick.enable = true; # task tracker on :2021, data in ~/SelfHosted/Donetick
      octoprint = {
        enable = true; # Ender 3 Neo (Marlin) over USB, web UI on :5000
        webcam.host = "192.168.18.110"; # address the browser uses for live view
      };
    };
  };

  # Enable password login for OpenSSH (initially convenient for headless setup)
  services.openssh.settings.PasswordAuthentication = lib.mkForce true;

  # Catppuccin theme for CLI tools (starship, btop, bat, etc.)
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "mauve";
  };

  users.users.jampyvi.hashedPassword = "$6$aGcOhn9g1.uBso1m$i3Pm8hQ8Ao.4bjS8oqU0mYyxfZwSBUCWzFa045uimCfelSVl/fNmZHzZ5bHN2ouEYYgA6zucTYZsMKoE18JFF/";

  # Raspberry Pi / SD Image settings
  # The sd-image-aarch64 module will handle the bootloader and filesystem setup.
  # We just specify some custom kernel settings.
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    supportedFilesystems = lib.mkForce ["vfat" "ext4"];
  };

  # Custom packages for PugNix server
  environment.systemPackages = with pkgs; [
    lsof
    unzip
    tealdeer
    docker-compose
    gh
    micro
    nmap
    superfile
    zellij
  ];

  system.stateVersion = "26.05";
}
