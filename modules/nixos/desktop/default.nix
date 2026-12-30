# Desktop workstation. Everything here is gated behind `husky.desktop.enable`
# (or a finer `husky.desktop.*` toggle), so a host opts in from its own file.
{
  imports = [
    ./baseline.nix
    ./boot.nix
    ./flatpak.nix
    ./gaming.nix
    ./greeter
    ./nscd.nix
    ./unstable-fixes.nix
    ./packages.nix
    ./polkit.nix
    ./ryoku.nix
  ];
}
