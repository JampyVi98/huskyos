{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.husky.desktop;
in {
  options.husky.desktop.enable = lib.mkEnableOption "desktop workstation baseline";

  config = lib.mkIf cfg.enable {
    # Ryoku themes the desktop; catppuccin only covers what Ryoku does not.
    catppuccin = {
      enable = true;
      autoEnable = false;
      flavor = "mocha";
      accent = "sapphire";
      plymouth.enable = true;
      tty.enable = true;
    };

    hardware.enableAllFirmware = true;

    services.xserver.xkb = {
      layout = "latam";
    };

    console.keyMap = "la-latin1";

    users.users.jampyvi.extraGroups = [
      "input"
      "sound"
      "video"
      "audio"
    ];

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
      package = pkgs.bluez5-experimental;
      settings = {
        General = {
          Experimental = true;
          FastConnectable = true;
        };
        Policy = {
          AutoEnable = true;
        };
      };
    };

    hardware.uinput.enable = true;
    hardware.logitech.wireless.enable = true;

    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        nerd-fonts.iosevka
        inter
        corefonts
        vista-fonts
      ];
      fontconfig = {
        enable = true;
        defaultFonts = {
          sansSerif = [
            "Inter"
            "Iosevka"
          ];
          serif = ["Iosevka"];
          monospace = ["JetBrainsMono Nerd Font"];
        };
      };
      fontDir.enable = true;
    };

    programs.dconf.enable = true;
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        glib
        libGL
        libglvnd
        libX11
        libXcursor
        libXrandr
        libXi
        libXinerama
        libXext
        libXfixes
        libXrender
        libXcomposite
        libXdamage
        libxshmfence
        libxcb
        libxkbcommon
        wayland
        fontconfig
        freetype
        fribidi
        openssl
        alsa-lib
        dbus
        udev
        nspr
        nss
        at-spi2-atk
        at-spi2-core
        cups
        expat
        libdrm
        mesa
        libgbm
        cairo
        pango
        gdk-pixbuf
        gtk3
        gtk4
        harfbuzz
        libjpeg
        libpng
        libopus
        libvpx
        libevent
        ffmpeg
      ];
    };
    services.envfs.enable = true;
    documentation.doc.enable = false;
    environment.localBinInPath = true;
    environment.extraInit = ''
      export PATH="$HOME/.herdr-projects/data/bin:$PATH"
    '';

    services = {
      syncthing = {
        enable = true;
        user = "jampyvi";
        dataDir = "/home/jampyvi/Documents/syncthing";
        configDir = "/home/jampyvi/.config/syncthing";
        openDefaultPorts = true;
      };
      libinput.enable = true;
      upower.enable = true;
      gvfs.enable = true;
      udisks2.enable = true;
      power-profiles-daemon.enable = true;
      pipewire = {
        enable = true;
        pulse.enable = true;
        alsa.enable = true;
      };
    };
    security.rtkit.enable = true;

    xdg.portal.enable = true;
    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];
  };
}
