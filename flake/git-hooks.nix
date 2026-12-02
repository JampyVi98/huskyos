# Pre-commit hooks, installed by the dev shell (`nix develop` or direnv) and
# also run by `nix flake check` and CI.
{inputs, ...}: {
  imports = [inputs.git-hooks.flakeModule];

  perSystem.pre-commit = {
    check.enable = true;

    settings = {
      excludes = ["flake.lock"];
      hooks = {
        alejandra.enable = true;
        deadnix.enable = true;
        statix.enable = true;
      };
    };
  };
}
