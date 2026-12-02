{
  lib,
  self,
  ...
}: {
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = ["https://nix-community.cachix.org"];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
      # Lets wheel users push closures, e.g. `nh os switch --target-host`.
      # (root is always trusted by the NixOS default.)
      trusted-users = ["@wheel"];
    };

    optimise = {
      automatic = true;
      dates = ["weekly"];
    };
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [self.overlays.default]; # pkgs.husky.*, see flake/pkgs
  };

  # nh drives rebuilds and garbage collection. With `flake` set and every
  # nixosConfigurations attribute named after its host's hostName, a bare
  # `nh os switch` picks the right host on its own.
  programs.nh = {
    enable = true;
    flake = "/home/jampyvi/nixos";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = lib.mkDefault "--keep-since 7d --keep 5";
    };
  };
}
