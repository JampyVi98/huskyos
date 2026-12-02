# Every host is built by `mkHost`: ./<hostname> plus ../modules/nixos/core,
# Home Manager and a profile from ../home/profiles.
#
# The attribute name *is* the hostname. Both `nh os switch` (no -H) and
# Ryoku's updater (`programs.ryoku.updateFlake` + "#" + hostName) look the
# host up by hostName, so the two must never drift apart.
{
  inputs,
  self,
  ...
}: let
  mkHost = {
    hostname,
    system,
    nixpkgs,
    home-manager,
    homeProfile,
    modules ? [],
  }:
    nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs self;};
      modules =
        [
          {
            networking.hostName = hostname;
            nixpkgs.hostPlatform = system;
          }
          ./${hostname}
          ../modules/nixos/core
          inputs.catppuccin.nixosModules.catppuccin
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = {inherit inputs self;};
              users.jampyvi.imports = [homeProfile];
            };
          }
        ]
        ++ modules;
    };
in {
  flake.nixosConfigurations = {
    # Desktop workstation: AMD CPU/iGPU + NVIDIA dGPU, Ryoku on niri.
    huskynix = mkHost {
      hostname = "huskynix";
      system = "x86_64-linux";
      nixpkgs = inputs.nixpkgs-unstable;
      home-manager = inputs.home-managerU;
      homeProfile = ../home/profiles/desktop.nix;
    };

    # Raspberry Pi homelab server (Pi-hole, Hermes agent).
    pugnix = mkHost {
      hostname = "pugnix";
      system = "aarch64-linux";
      nixpkgs = inputs.nixpkgs-stable;
      home-manager = inputs.home-managerS;
      homeProfile = ../home/profiles/server.nix;
      modules = ["${inputs.nixpkgs-stable}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"];
    };
  };
}
