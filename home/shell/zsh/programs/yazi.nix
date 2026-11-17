{
  # ~/.config/yazi/yazi.toml is owned by Ryoku: ryoku materialize rewrites it
  # on every activation. Keep yazi installed and integrated, but leave the
  # config to Ryoku (its overrides belong in ~/.config/ryoku/user_edits).
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y";
  };
}
