# Home profile for the Ryoku desktop (huskynix).
_: {
  imports = [
    ../desktop
    ../editors/antigravity
    ../editors/micro.nix
    ../editors/vscode
    ../programs
    ../shell/zsh
  ];
  # Ryoku's matugen writes these palettes; the configs only point at them.
  programs.micro.settings.colorscheme = "matugen";
  programs.alacritty.settings.general.import = ["~/.config/alacritty/colors.toml"];
  # ANSI makes bat follow the terminal palette, which Ryoku renders.
  programs.bat.config.theme = "ansi";
  # Ryoku's matugen writes the live palette to ~/.config/ghostty/ryoku-colors
  # and seeds ~/.config/ghostty/user.conf for overrides; this config only
  # pulls both in, the same way Ryoku's own shipped ghostty config does.
  programs.ghostty = {
    enable = true;
    settings.config-file = [
      "ryoku-colors"
      "?user.conf"
    ];
  };
  programs.zed-editor.enable = true;
  programs.prismlauncher.enable = true;

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };
}
