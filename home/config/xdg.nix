{
  lib,
  ...
}: {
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

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
  };

  home.activation.ensureNoctaliaConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p $HOME/.config/niri
    if [ ! -f $HOME/.config/niri/noctalia.kdl ]; then
      touch $HOME/.config/niri/noctalia.kdl
    fi
  '';
}
