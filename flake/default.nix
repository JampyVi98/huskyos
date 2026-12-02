# Flake outputs that are not NixOS hosts: own packages, dev shell, linters.
{
  inputs,
  lib,
  self,
  ...
}: {
  imports = [
    ./git-hooks.nix
    ./pkgs
    ./shell.nix
  ];

  perSystem = {system, ...}: {
    # There is no input called `nixpkgs`; tooling and packages use unstable.
    _module.args.pkgs = inputs.nixpkgs-unstable.legacyPackages.${system};

    # The Pi's SD image is built from the desktop through binfmt emulation
    # (boot.binfmt.emulatedSystems on huskynix): nix build .#pugnix-image
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      pugnix-image = self.nixosConfigurations.pugnix.config.system.build.sdImage;
    };
  };
}
