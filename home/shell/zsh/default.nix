{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./programs/bat.nix
    ./programs/dircolors.nix
    ./programs/direnv.nix
    ./programs/eza.nix
    ./programs/fnm.nix
    ./programs/fzf.nix
    ./programs/nix-search.nix
    ./programs/starship.nix
    ./programs/yazi.nix
    ./programs/zoxide.nix
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    envExtra = ''
      if [[ ":$PATH:" != *":/run/wrappers/bin:"* ]]; then
        export PATH="/run/wrappers/bin:$PATH"
      fi
      if [[ ":$PATH:" != *":$HOME/.herdr-projects/data/bin:"* ]]; then
        export PATH="$HOME/.herdr-projects/data/bin:$PATH"
      fi
    '';

    autosuggestion = {
      enable = true;
      strategy = ["history" "completion"];
    };

    syntaxHighlighting = {
      enable = true;
      highlighters = ["main" "brackets" "pattern" "cursor" "regexp" "root" "line"];
    };

    shellAliases = let
      inherit (lib) getExe;
      inherit (pkgs) bat ripgrep dust procs;
    in {
      cat = "${getExe bat} --color=always --theme=base16 --style=plain --paging=never";
      du = "${getExe dust}";
      grep = "${getExe ripgrep}";
      ps = "${getExe procs}";

      cp = "cp -iv";
      rm = "rm -iv";
      mv = "mv -iv";

      nb = "nix-build";
      nd = "nix develop";
      nr = "nix run";
      ns = "nix-shell -p";
      nu = "nix-update";
      # nh reads the flake path from NH_FLAKE (programs.nh.flake) and the
      # host from the hostname, so the local host needs neither.
      nos = "nh os switch -e /run/wrappers/bin/sudo";
      npu = "nh os switch --update -e /run/wrappers/bin/sudo";
      nrp = "nh os switch -H pugnix --target-host jampyvi@192.168.18.110";

      cleanup = "nh clean all --keep-since 3d";
      repair = "nix-store --verify --check-contents --repair";

      spf = "superfile";
      lz = "lazyssh";
      lg = "lazygit";
      ld = "lazydocker";
      antigravity = "agy";
      port_forward = "while true ; do date ; natpmpc -a 1 0 udp 60 -g 10.2.0.1 && natpmpc -a 1 0 tcp 60 -g 10.2.0.1 || { echo -e 'ERROR with natpmpc command \a' ; break ; } ; sleep 45 ; done";
    };

    plugins = with pkgs; [
      {
        name = "zsh-forgit";
        src = zsh-forgit;
        file = "share/zsh/zsh-forgit/forgit.plugin.zsh";
      }
      {
        name = "zsh-autopair";
        src = zsh-autopair;
        file = "share/zsh/zsh-autopair/autopair.zsh";
      }
      {
        name = "zsh-you-should-use";
        src = zsh-you-should-use;
        file = "share/zsh/plugins/you-should-use/you-should-use.plugin.zsh";
      }
      {
        name = "zsh-nix-shell";
        src = zsh-nix-shell;
        file = "share/zsh-nix-shell/nix-shell.plugin.zsh";
      }
      # {
      #   name = "zsh-vi-mode";
      #   src = zsh-vi-mode;
      #   file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      # }
    ];

    # initContent = lib.mkMerge [
    #   (lib.mkOrder 1000 ''
    #     export EZA_CONFIG_DIR="$HOME/.config/eza"
    #     export EZA_ICONS_AUTO=1
    #   '')
    #   (lib.mkOrder 1500 ''
    #     eval "$(${pkgs.starship}/bin/starship init zsh)"
    #   '')
    # ];
    history.size = 10000;
    oh-my-zsh = {
      enable = true;
      package = pkgs.oh-my-zsh;
      plugins = [
        "sudo"
        "git"
        "nmap"
      ];
    };
  };
}
