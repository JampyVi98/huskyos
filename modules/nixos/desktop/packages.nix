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
    nix-search-tv
    nil
    parted
    parallel
    pciutils
    ripgrep
    screen
    smartmontools
    statix
    tealdeer
    unzip
    usbutils
    wev
    wget
    whois
  ];

  devPackages = with pkgs; [
    antigravity-cli
    astro-language-server
    bubblewrap
    codex
    google-lighthouse
    nodejs_24
    pnpm
    (python3.withPackages (ps:
      with ps; [
        pip
        virtualenv
        setuptools
        wheel
      ]))
    spec-kit
    uv
  ];

  appsPackages = with pkgs; [
    bitwarden-desktop
    claude-code
    vesktop
    element-desktop
    gimp
    easyeffects
    qpwgraph
    gpu-screen-recorder-gtk
    pear-desktop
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
