{pkgs, ...}: {
  home = {
    username = "jampyvi";
    homeDirectory = "/home/jampyvi";
    stateVersion = "25.05";
    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.herdr-projects/data/bin"
    ];
    packages = with pkgs.husky; [
      astro
      create-astro
      kando-term-run
      playwright-cli
    ];
  };

  programs.home-manager.enable = true;
  programs.fuzzel.enable = true;

  # btop is owned by Ryoku: ryoku materialize rewrites ~/.config/btop/btop.conf
  # on every activation, so Home Manager cannot own that file. btop itself is
  # installed system-wide by the Ryoku module.

  # gnome-keyring is started and unlocked by PAM at login
  # (services.gnome.gnome-keyring on the NixOS side); a second, Home Manager
  # managed daemon would only compete with it for the secrets bus name.

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
  };

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = ["qemu:///system"];
      uris = ["qemu:///system"];
    };
  };
}
