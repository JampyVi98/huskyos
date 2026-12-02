{
  pkgs,
  inputs,
  ...
}: let
  heroic-wrapped = pkgs.symlinkJoin {
    name = "heroic";
    paths = [
      (pkgs.writeShellScriptBin "heroic" ''
        exec ${pkgs.steam-run}/bin/steam-run ${pkgs.heroic}/bin/heroic "$@"
      '')
      pkgs.heroic
    ];
  };
in {
  nixpkgs.overlays = [
    (final: prev: {
      weston = prev.weston.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace libweston/backend-drm/state-propose.c \
            --replace-fail 'if (!cursor_plane || device->cursors_are_broken) {' \
                           'if (!cursor_plane || device->cursors_are_broken || getenv("WESTON_NO_CURSOR_PLANES") || getenv("WLR_NO_HARDWARE_CURSORS")) {'
          substituteInPlace libweston/backend-drm/drm.c \
            --replace-fail 'if (!device->cursors_are_broken)' \
                           'if (!device->cursors_are_broken && !getenv("WESTON_NO_CURSOR_PLANES") && !getenv("WLR_NO_HARDWARE_CURSORS"))' \
            --replace-fail 'cursor_plane =
		drm_output_find_special_plane(device, output,
					      WDRM_PLANE_TYPE_CURSOR);' \
                           'if (getenv("WESTON_NO_CURSOR_PLANES") || getenv("WLR_NO_HARDWARE_CURSORS"))
		cursor_plane = NULL;
	else
		cursor_plane = drm_output_find_special_plane(device, output, WDRM_PLANE_TYPE_CURSOR);'
        '';
      });
      kdePackages = prev.kdePackages.overrideScope (kfinal: kprev: {
        sddm = prev.lib.makeOverridable (args:
          let
            res = kprev.sddm.override args;
          in
            res.overrideAttrs (old: {
              buildCommand = builtins.replaceStrings
                [ "--set SDDM_GREETER_DIR $out/bin" ]
                [ "--set SDDM_GREETER_DIR $out/bin --set-default QT_QPA_PLATFORMTHEME generic --set-default XCURSOR_PATH /run/current-system/sw/share/icons --set-default XCURSOR_THEME BreezeX-RosePine-Linux --set-default XCURSOR_SIZE 24" ]
                old.buildCommand;
            })
        ) { };
      });
      opencode =
        if prev.opencode.version == "2.2.5"
        then
          prev.opencode.overrideAttrs (old: {
            node_modules = old.node_modules.overrideAttrs (_: {
              outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
            });
          })
        else prev.opencode;
    })
  ];
  imports = [
    ./hardware-configuration.nix
    # ./backup.nix
    ../../../modules/baseline.nix # <-- shared config between laptop/desktop
    ../../../modules/flatpak.nix
    ../../../modules/niri.nix #     <-- niri environment
    ../../../modules/ryoku.nix # <-- ryoku environment
    ../../../modules/kde.nix # <-- kde environment
    ../../../modules/mount.nix
    ../../../modules/packages.nix
    ../../../modules/ssh.nix
    ../../../modules/nvidia.nix
    ../../../modules/amd.nix
    ../../../modules/virtualization.nix
    ../../../modules/polkit.nix
    ../../../modules/fingerprint.nix
    ../../../modules/nscd.nix
  ];

  # hostname
  networking.hostName = "HuskyNix";

  # Display Manager: Ryoku SDDM theme
  services.displayManager.noctalia-greeter.enable = false;
  services.displayManager.sddm = {
    enable = true;
    settings = {
      General = {
        GreeterEnvironment = "QT_QPA_PLATFORMTHEME=generic,XCURSOR_PATH=/run/current-system/sw/share/icons,XCURSOR_THEME=BreezeX-RosePine-Linux,XCURSOR_SIZE=24,XDG_DATA_DIRS=/run/current-system/sw/share";
      };
      Theme = {
        CursorTheme = "BreezeX-RosePine-Linux";
        CursorSize = 24;
      };
    };
    wayland.compositorCommand = let
      westonIni = pkgs.writeText "weston.ini" ''
        [core]
        cursor-theme=BreezeX-RosePine-Linux
        cursor-size=24

        [shell]
        cursor-theme=BreezeX-RosePine-Linux
        cursor-size=24

        [libinput]
        enable-tap=true
        left-handed=false

        [keyboard]
        keymap_model=pc104
        keymap_layout=latam
        keymap_options=terminate:ctrl_alt_bksp

        [output]
        name=DP-9
        mode=off

        [output]
        name=HDMI-A-2
        mode=off

        [output]
        name=DP-10
        mode=preferred
      '';
    in "env WESTON_NO_CURSOR_PLANES=1 WLR_NO_HARDWARE_CURSORS=1 ${pkgs.weston}/bin/weston --renderer=pixman --shell=kiosk -c ${westonIni}";
  };
  systemd.services.display-manager.environment = {
    QT_QPA_PLATFORMTHEME = "generic";
    XDG_DATA_DIRS = "/run/current-system/sw/share";
    XCURSOR_PATH = "/run/current-system/sw/share/icons";
    XCURSOR_THEME = "BreezeX-RosePine-Linux";
    XCURSOR_SIZE = "24";
  };
  catppuccin.sddm.enable = false;

  system.activationScripts.ryokuFingerprintFixes = {
    text = ''
      # 1. Declaratively configure lockscreen PAM service with fprintd module
      for p in /home/jampyvi/.local/share/quickshell-lockscreen/assets/pam /home/jampyvi/.local/share/ryoku/qylock-next/lockscreen/assets/pam; do
        if [ -d "$p" ]; then
          cat <<'EOF' > "$p/ryoku-lock"
#%PAM-1.0
auth       sufficient ${pkgs.fprintd}/lib/security/pam_fprintd.so timeout=-1
auth       required   ${pkgs.linux-pam}/lib/security/pam_deny.so
account    required   ${pkgs.linux-pam}/lib/security/pam_unix.so
password   required   ${pkgs.linux-pam}/lib/security/pam_deny.so
session    required   ${pkgs.linux-pam}/lib/security/pam_unix.so
EOF
          chown jampyvi:users "$p/ryoku-lock"
          chmod 0600 "$p/ryoku-lock"
        fi
      done

      # 2. Patch SDDM theme Main.qml to allow empty-password fingerprint arming & fix Wayland cursor hover
      ${pkgs.python3}/bin/python3 -c '
import os

old_login = """        if (passInput.text.length === 0) {
            errText.text = ""
            passInput.forceActiveFocus()
            return
        }"""
new_login = """        // Touch / Fingerprint path: directly arm SDDM PAM on empty submission
        if (passInput.text.length === 0) {
            doLogin()
            return
        }"""

old_cursor = """    // Wayland Cursor Fix
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: -1
    }"""
new_cursor = """    // Wayland Cursor Fix (enabled hover & non-blocking)
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.ArrowCursor
    }"""

for path in ["/var/lib/ryoku/sddm-theme/Main.qml", "/home/jampyvi/.local/share/qylock/themes/clockwork/orbital/Main.qml"]:
    try:
        if not os.path.exists(path):
            continue
        mode = os.stat(path).st_mode
        os.chmod(path, 0o644)
        with open(path, "r") as f:
            c = f.read()
        changed = False
        if old_login in c:
            c = c.replace(old_login, new_login)
            changed = True
        if old_cursor in c:
            c = c.replace(old_cursor, new_cursor)
            changed = True
        if changed:
            with open(path, "w") as f:
                f.write(c)
        os.chmod(path, mode)
    except Exception:
        pass
'

      # 3. Provision SDDM home icon fallbacks
      mkdir -p /var/lib/sddm/.icons/default /var/lib/sddm/.local/share/icons
      cat <<'EOF' > /var/lib/sddm/.icons/default/index.theme
[Icon Theme]
Name=Default
Comment=Default Cursor Theme
Inherits=BreezeX-RosePine-Linux
EOF
      ln -sfn /run/current-system/sw/share/icons/BreezeX-RosePine-Linux/cursors /var/lib/sddm/.icons/default/cursors
      ln -sfn /run/current-system/sw/share/icons/BreezeX-RosePine-Linux /var/lib/sddm/.icons/BreezeX-RosePine-Linux
      ln -sfn /run/current-system/sw/share/icons/BreezeX-RosePine-Linux /var/lib/sddm/.local/share/icons/BreezeX-RosePine-Linux
      chown -R sddm:sddm /var/lib/sddm/.icons /var/lib/sddm/.local/share/icons 2>/dev/null || true
      chmod -R a+rX /var/lib/sddm/.icons /var/lib/sddm/.local/share/icons 2>/dev/null || true
    '';
  };

  workstation = {
    baseline = {
      enable = true; # enable baseline config
      packages = {
        tools = true; # enable common suite of CLI tools
        dev = true; # enable common langs/lang related tools
        apps = true; # enable common desktop applications
        cybersec = true; # enable pentesting and cybersecurity tools
      };
    };
    niri.enable = true; # change to a different profile if you want
    ryoku.enable = true;
    kde.enable = false;
    polkit.enable = true;
    ssh.enable = true; # enable default ssh configuration + authorized yubikeys
    virtualization.enable = true; # enable QEMU/KVM virtualization
    flatpak = {
      enable = true;
      onCalendar = "weekly";
      packages = [
        "flathub:app/com.github.tchx84.Flatseal//stable"
        "flathub:app/io.github.flattool.Warehouse//stable"
      ];
    };
  };

  # environments, switch to true or false as needed
  # workstation.hypr.enable = true;
  # workstation.gnome.enable = true;
  # workstation.kde.enable = true;
  # workstation.xfce.enable = true;

  mount = {
    media.enable = true;
    games.enable = true;
  };

  programs.steam = {
    enable = true;
  };
  programs.gamemode.enable = true;
  programs.coolercontrol.enable = true;
  services.ratbagd.enable = true;
  hardware.cpu.amd.updateMicrocode = true;
  boot.binfmt.emulatedSystems = ["aarch64-linux"];

  hardware.graphics = {
    enable = true;
  };

  hardware.nvidia.prime = {
    offload = {
      enable = true;
      enableOffloadCmd = true;
    };
    nvidiaBusId = "PCI:1:0:0";
    amdgpuBusId = "PCI:22:0:0";
  };

  environment.systemPackages = with pkgs; [
    lm_sensors
    steam-run
    heroic-wrapped
    input-remapper
    v4l-utils
    mangohud
    protonup-qt
  ];

  networking.firewall = {
    allowedTCPPorts = [25565];
  };

  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = ["/"];
  };
}
