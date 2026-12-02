{pkgs, ...}: let
  heroic-wrapped = pkgs.symlinkJoin {
    name = "heroic";
    paths = [
      (pkgs.writeShellScriptBin "heroic" ''
        exec ${pkgs.steam-run}/bin/steam-run ${pkgs.heroic}/bin/heroic "$@"
      '')
      pkgs.heroic
    ];
  };
in {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/desktop
    ../../modules/nixos/hardware/amd.nix
    ../../modules/nixos/hardware/fingerprint.nix
    ../../modules/nixos/hardware/mounts.nix
    ../../modules/nixos/hardware/nvidia.nix
    ../../modules/nixos/services
  ];

  networking.hostName = "HuskyNix";

  husky = {
    desktop = {
      enable = true;
      packages = {
        tools = true; # common suite of CLI tools
        dev = true; # languages and language tooling
        apps = true; # desktop applications
        cybersec = true; # pentesting and security tools
      };
      ryoku.enable = true;
      # Only the main monitor lights up at the login screen.
      greeter.outputs = [
        {
          name = "DP-9";
          mode = "off";
        }
        {
          name = "HDMI-A-2";
          mode = "off";
        }
        {name = "DP-10";}
      ];
      flatpak = {
        enable = true;
        onCalendar = "weekly";
        packages = [
          "flathub:app/com.github.tchx84.Flatseal//stable"
          "flathub:app/io.github.flattool.Warehouse//stable"
        ];
      };
    };

    services = {
      ssh.enable = true;
      virtualization.enable = true;
    };

    mounts = {
      media.enable = true;
      games.enable = true;
    };
  };

  programs.steam = {
    enable = true;
  };
  programs.gamemode.enable = true;
  programs.coolercontrol.enable = true;
  services.ratbagd.enable = true;
  hardware.cpu.amd.updateMicrocode = true;
  boot.binfmt.emulatedSystems = ["aarch64-linux"];

  hardware.graphics = {
    enable = true;
  };

  hardware.nvidia.prime = {
    offload = {
      enable = true;
      enableOffloadCmd = true;
    };
    nvidiaBusId = "PCI:1:0:0";
    amdgpuBusId = "PCI:22:0:0";
  };

  environment.systemPackages = with pkgs; [
    lm_sensors
    steam-run
    heroic-wrapped
    input-remapper
    v4l-utils
    mangohud
    protonup-qt
  ];

  networking.firewall = {
    allowedTCPPorts = [25565];
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = ["/"];
  };
}
