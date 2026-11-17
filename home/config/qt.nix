{
  pkgs,
  lib,
  ...
}: {
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";
  };

  xdg.configFile = {
    "Kvantum" = {
      source = "${pkgs.catppuccin-kvantum.override {
        accent = "sapphire";
        variant = "mocha";
      }}/share/Kvantum";
      recursive = true;
    };

    "Kvantum/kvantum.kvconfig".text = lib.generators.toINI {} {
      General.theme = "catppuccin-mocha-sapphire";
    };

    # qt6ct/qt6ct.conf is owned by Ryoku (materialize rewrites it on every
    # activation), so only the qt5ct override stays with Home Manager.
    "qt5ct/qt5ct.conf".text = lib.generators.toINI {} {
      Appearance = {
        custom_palette = false;
        icon_theme = "ryoku-folders";
        standard_dialogs = "xdgdesktopportal";
        style = "kvantum-dark";
      };

      Fonts = {
        fixed = ''"GeistMono Nerd Font,12,-1,5,50,0,0,0,0,0,Regular"'';
        general = ''"Geist,12,-1,5,50,0,0,0,0,0"'';
      };
    };
  };
}
