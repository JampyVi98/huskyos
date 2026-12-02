# Every host is built by `mkHost`: the host directory (./<hostname>) plus the
# Home Manager glue, with a Home Manager profile from ../home/profiles.
# Host-wide behaviour lives in ../modules/nixos and is switched on per host
# through the `husky.*` options.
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
      inherit system;
      specialArgs = {inherit inputs self;};
      modules =
        [
          ./${hostname}
          home-manager.nixosModules.home-manager
        ]
        ++ modules
        ++ [
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = {inherit inputs self;};
              sharedModules = [
                (
                  {osConfig, ...}: {
                    _module.args.hostName = osConfig.networking.hostName;
                  }
                )
              ];
              users.jampyvi.imports = [homeProfile];
            };
          }
        ];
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
      modules = [
        inputs.flatpaks.nixosModules.default
        inputs.agenix.nixosModules.default
        inputs.catppuccin.nixosModules.catppuccin
        inputs.lanzaboote.nixosModules.lanzaboote
      ];
    };

    # Raspberry Pi homelab server (Pi-hole, Hermes agent).
    pugnix = mkHost {
      hostname = "pugnix";
      system = "aarch64-linux";
      nixpkgs = inputs.nixpkgs-stable;
      home-manager = inputs.home-managerS;
      homeProfile = ../home/profiles/server.nix;
      modules = [
        "${inputs.nixpkgs-stable}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
        inputs.catppuccin.nixosModules.catppuccin
      ];
    };
  };
}
