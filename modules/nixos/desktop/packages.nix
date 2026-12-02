{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.husky.desktop.packages;
  toolsPackages = with pkgs; [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    alejandra
    blueman
    curl
    deadnix
    dig
    dysk
    dust
    ffmpeg
    file
    glow
    jq
    killall
    lazygit
    lazyssh
    loupe
    lsof
    manga-tui
    mcp-nixos
    nh
    networkmanagerapplet
    nix-search-tv
    nil
    parted
    parallel
    pciutils
    resources
    ripgrep
    screen
    smartmontools
    statix
    steam-run
    tealdeer
    unzip
    usbutils
    wev
    wget
    whois
    wtype
  ];

  devPackages = with pkgs; [
    antigravity-cli
    astro-language-server
    bubblewrap
    codex
    docker-compose
    fnm
    google-lighthouse
    nodejs_24
    pnpm
    (python312.withPackages (ps:
      with ps; [
        pip
        virtualenv
        setuptools
        wheel
      ]))
    spec-kit
    uv
    tectonic
    texlab
    typst
  ];

  appsPackages = with pkgs; [
    bitwarden-desktop
    claude-code
    vesktop
    element-desktop
    file-roller
    gimp
    easyeffects
    qpwgraph
    gpu-screen-recorder-gtk
    pear-desktop
    grim
    slurp
    satty
    gnome-calculator
    gnome-disk-utility
    gnome-boxes
    herdr-core
    herdr-desktop
    lazydocker
    libreoffice
    lutris
    kando
    mission-center
    nvtop
    piper
    teams-for-linux
    vivaldi
    vivaldi-ffmpeg-codecs
    vlc
    wineWow64Packages.waylandFull
    winetricks
    zathura
  ];

  cybersecPackages = with pkgs; [
    burpsuite
    hashcat
    john
    metasploit
    nmap
    sqlmap
    wireshark
  ];
in {
  options.husky.desktop.packages = {
    tools = lib.mkEnableOption "CLI tools and utilities";
    dev = lib.mkEnableOption "Development tools";
    apps = lib.mkEnableOption "Desktop applications";
    cybersec = lib.mkEnableOption "Pentesting and security tools";
  };

  config = {
    environment.systemPackages =
      (lib.optionals cfg.tools toolsPackages)
      ++ (lib.optionals cfg.dev devPackages)
      ++ (lib.optionals cfg.apps appsPackages)
      ++ (lib.optionals cfg.cybersec cybersecPackages);
  };
}
