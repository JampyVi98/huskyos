{
  pkgs,
  ...
}: {
  # Herdr TUI. The desktop app (herdr-desktop) and its `hc` CLI are installed
  # system-wide from modules/packages.nix.
  #
  # `settings` is intentionally left empty: the existing
  # ~/.config/herdr/config.toml stays unmanaged. Declare settings here (and
  # set mutableSettings = true if you still want to edit the file by hand).
  programs.herdr.enable = true;

  # Agent-facing manual for herdr-core (`hc`). The desktop window has its own
  # manual available with `herdr-app --skill`.
  home.file.".agents/skills/herdr-core".source =
    "${pkgs.herdr-core}/share/skills/herdr-core/herdr-core";
}
