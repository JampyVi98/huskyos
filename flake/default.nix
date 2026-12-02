# Flake-level outputs that are not NixOS hosts.
{
  lib,
  self,
  ...
}: {
  perSystem = {system, ...}: {
    # The Pi's SD image is built from the desktop through binfmt emulation
    # (boot.binfmt.emulatedSystems on huskynix): nix build .#pugnix-image
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      pugnix-image = self.nixosConfigurations.pugnix.config.system.build.sdImage;
    };
  };
}
