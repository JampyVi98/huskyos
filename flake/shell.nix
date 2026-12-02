{
  perSystem = {
    config,
    pkgs,
    ...
  }: {
    devShells.default = pkgs.mkShell {
      name = "huskyos";

      shellHook = config.pre-commit.installationScript;

      packages = with pkgs; [
        alejandra
        deadnix
        nh
        nil
        statix
      ];
    };

    formatter = pkgs.alejandra;
  };
}
