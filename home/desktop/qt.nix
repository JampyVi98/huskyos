{lib, ...}: {
  # Ryoku owns Qt theming through qt6ct (Fusion + its matugen palette).
  qt = {
    enable = true;
    platformTheme.name = "qtct";
  };

  # qt6ct/qt6ct.conf is owned by Ryoku (materialize rewrites it on every
  # activation), so only qt5ct stays with Home Manager, mirroring Ryoku's
  # style and palette.
  xdg.configFile."qt5ct/qt5ct.conf".text = lib.generators.toINI {} {
    Appearance = {
      color_scheme_path = "~/.config/qt6ct/colors/ryoku.conf";
      custom_palette = true;
      icon_theme = "ryoku-folders";
      standard_dialogs = "xdgdesktopportal";
      style = "Fusion";
    };

    Fonts = {
      fixed = ''"GeistMono Nerd Font,12,-1,5,50,0,0,0,0,0,Regular"'';
      general = ''"Geist,12,-1,5,50,0,0,0,0,0"'';
    };
  };
}
