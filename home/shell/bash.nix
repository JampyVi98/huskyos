{pkgs, ...}: {
  programs.bash = {
    enable = true;
    shellAliases = {
      ls = "eza";
      spf = "superfile";
      battery-health = "upower -i /org/freedesktop/UPower/devices/battery_BAT0";
      nix-forge2git = "rsync -avh --delete --exclude='.git' ~/nixos/ ~/git-repos/nix-cb/";
      yz = "yazi";
    };
    initExtra = ''
      if [[ ":$PATH:" != *":$HOME/.herdr-projects/data/bin:"* ]]; then
        export PATH="$HOME/.herdr-projects/data/bin:$PATH"
      fi
      export EZA_CONFIG_DIR="$HOME/.config/eza"
      export EZA_ICONS_AUTO=1
    '';
  };
}
