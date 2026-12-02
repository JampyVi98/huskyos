# Home profile for the headless Raspberry Pi (pugnix).
{inputs, ...}: {
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    inputs.hermes-agent.homeManagerModules.default
    ../programs/hermes.nix
    ../shell/zsh
  ];

  home = {
    username = "jampyvi";
    homeDirectory = "/home/jampyvi";
    stateVersion = "26.05";
  };

  catppuccin.autoEnable = true;
  programs.home-manager.enable = true;
  programs.btop = {
    enable = true;
    settings = {
      theme_background = true;
      truecolor = true;
    };
  };
}
