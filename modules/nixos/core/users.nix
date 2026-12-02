# The one user on every host. Modules that need extra groups (docker,
# libvirtd, ...) add them next to the service that needs them.
{pkgs, ...}: {
  users.users.jampyvi = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  programs.zsh.enable = true;
  environment.pathsToLink = ["/share/zsh"];
}
