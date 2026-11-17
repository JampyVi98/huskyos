{
  ...
}: {
  # GTK settings are owned by Ryoku: ryoku materialize rewrites
  # ~/.config/gtk-3.0/settings.ini and gtk-4.0/settings.ini on every
  # activation, and the Ryoku shell rewrites them again on palette changes.
  # Home Manager's gtk module always writes those two files, so it is left
  # disabled here; the Ryoku session provides theme, icons, cursor and font.
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };
}
