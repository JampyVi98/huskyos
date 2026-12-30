_: {
  # ~/.config/niri/config.kdl is owned by Ryoku: ryoku materialize rewrites it
  # on every activation, and niri reads the per-machine overrides from
  # ~/.config/niri/user.kdl (seeded once, never touched by Ryoku).
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "com.system76.CosmicFiles.desktop";
      "x-scheme-handler/file" = "com.system76.CosmicFiles.desktop";
    };
  };

  # Ryoku installs Nautilus and khal for its own helpers (stash menu, calendar
  # widget), so they stay installed; these entries only hide their launchers.
  xdg.dataFile = {
    "applications/org.gnome.Nautilus.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Files
      Exec=nautilus --new-window %U
      NoDisplay=true
    '';
    "applications/khal.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=ikhal
      Exec=ikhal
      NoDisplay=true
    '';
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
  };
}
