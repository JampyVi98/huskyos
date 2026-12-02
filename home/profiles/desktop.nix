# Home profile for the Ryoku desktop (huskynix).
{inputs, ...}: {
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    ../desktop
    ../editors/antigravity
    ../editors/micro.nix
    ../editors/vscode
    ../programs
    ../services/prowl.nix
    ../shell/zsh
  ];
  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha"; # Sabor Mocha
    accent = "sapphire"; # Color de acento (mauve, pink, blue, green, etc.)
    micro.transparent = true;
    # Ryoku renders the ghostty palette; catppuccin would set `theme` over it.
    ghostty.enable = false;
  };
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
