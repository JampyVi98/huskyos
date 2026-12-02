# Shared by every host; hosts/default.nix imports it through mkHost.
# Nothing here is behind an option: if a setting is not true for every
# machine, it belongs in desktop/, server/ or the host itself.
{
  imports = [
    ./locale.nix
    ./networking.nix
    ./nix.nix
    ./users.nix
    ./zram.nix
  ];
}
