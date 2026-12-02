# Packages of this repo. Exposed two ways:
# - `nix build .#<name>` / `nix run .#<name>` (perSystem packages);
# - `pkgs.husky.<name>` inside the hosts, through overlays.default, which
#   modules/nixos/core applies. The `husky` namespace keeps them from
#   shadowing nixpkgs attributes of the same name.
let
  packagesFor = pkgs: let
    # Thin launcher for a JS CLI that is always fetched at its latest version.
    npx = name: spec:
      pkgs.writeShellScriptBin name ''
        exec ${pkgs.nodejs}/bin/npx -y ${spec} "$@"
      '';
  in {
    kando-term-run = pkgs.callPackage ./kando-term-run.nix {};
    playwright-cli = npx "playwright-cli" "@playwright/cli@latest";
    astro = npx "astro" "astro";
    create-astro = npx "create-astro" "create-astro";
  };
in {
  flake.overlays.default = final: _prev: {husky = packagesFor final;};

  perSystem = {pkgs, ...}: {
    packages = packagesFor pkgs;
  };
}
