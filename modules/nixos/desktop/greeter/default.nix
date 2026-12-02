# Login screen for the Ryoku desktop: SDDM running the Ryoku (qylock) theme
# on a weston kiosk compositor.
#
# Most of this exists to keep the cursor visible and the fingerprint reader
# usable at the greeter:
# - weston is patched so WESTON_NO_CURSOR_PLANES / WLR_NO_HARDWARE_CURSORS force
#   a software cursor (the NVIDIA + AMD hybrid setup draws no hardware cursor);
# - the SDDM wrapper and the greeter environment pin the Qt platform theme and
#   the cursor theme, which the greeter user has no session to inherit from;
# - an activation script patches the runtime copy of the theme and seeds the
#   sddm user's cursor fallbacks (see ./sddm-theme-patch.py).
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.husky.desktop.greeter;

  cursor = {
    theme = "BreezeX-RosePine-Linux";
    size = 24;
  };
  iconsDir = "/run/current-system/sw/share/icons";

  westonIni = pkgs.writeText "weston.ini" (
    ''
      [core]
      cursor-theme=${cursor.theme}
      cursor-size=${toString cursor.size}

      [shell]
      cursor-theme=${cursor.theme}
      cursor-size=${toString cursor.size}

      [libinput]
      enable-tap=true
      left-handed=false

      [keyboard]
      keymap_model=pc104
      keymap_layout=${config.services.xserver.xkb.layout}
      keymap_options=terminate:ctrl_alt_bksp
    ''
    + lib.concatMapStrings (output: ''

      [output]
      name=${output.name}
      mode=${output.mode}
    '')
    cfg.outputs
  );

  # Lock screen PAM service that accepts the fingerprint reader alone.
  ryokuLockPam = pkgs.writeText "ryoku-lock" ''
    #%PAM-1.0
    auth       sufficient ${pkgs.fprintd}/lib/security/pam_fprintd.so timeout=-1
    auth       required   ${pkgs.linux-pam}/lib/security/pam_deny.so
    account    required   ${pkgs.linux-pam}/lib/security/pam_unix.so
    password   required   ${pkgs.linux-pam}/lib/security/pam_deny.so
    session    required   ${pkgs.linux-pam}/lib/security/pam_unix.so
  '';

  cursorIndexTheme = pkgs.writeText "index.theme" ''
    [Icon Theme]
    Name=Default
    Comment=Default Cursor Theme
    Inherits=${cursor.theme}
  '';
in {
  options.husky.desktop.greeter.outputs = lib.mkOption {
    type = lib.types.listOf (lib.types.submodule {
      options = {
        name = lib.mkOption {
          type = lib.types.str;
          example = "DP-1";
        };
        mode = lib.mkOption {
          type = lib.types.str;
          default = "preferred";
          example = "off";
        };
      };
    });
    default = [];
    description = "weston [output] sections for the greeter, e.g. to switch off secondary monitors.";
  };

  config = lib.mkIf config.husky.desktop.ryoku.enable {
    nixpkgs.overlays = [
      (_final: prev: {
        weston = prev.weston.overrideAttrs (old: {
          postPatch =
            (old.postPatch or "")
            + ''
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

        kdePackages = prev.kdePackages.overrideScope (_kfinal: kprev: {
          sddm = prev.lib.makeOverridable (
            args:
              (kprev.sddm.override args).overrideAttrs (old: {
                buildCommand =
                  builtins.replaceStrings
                  ["--set SDDM_GREETER_DIR $out/bin"]
                  ["--set SDDM_GREETER_DIR $out/bin --set-default QT_QPA_PLATFORMTHEME generic --set-default XCURSOR_PATH ${iconsDir} --set-default XCURSOR_THEME ${cursor.theme} --set-default XCURSOR_SIZE ${toString cursor.size}"]
                  old.buildCommand;
              })
          ) {};
        });
      })
    ];

    services.displayManager.sddm = {
      enable = true;
      settings = {
        General.GreeterEnvironment = "QT_QPA_PLATFORMTHEME=generic,XCURSOR_PATH=${iconsDir},XCURSOR_THEME=${cursor.theme},XCURSOR_SIZE=${toString cursor.size},XDG_DATA_DIRS=/run/current-system/sw/share";
        Theme = {
          CursorTheme = cursor.theme;
          CursorSize = cursor.size;
        };
      };
      wayland.compositorCommand = "env WESTON_NO_CURSOR_PLANES=1 WLR_NO_HARDWARE_CURSORS=1 ${pkgs.weston}/bin/weston --renderer=pixman --shell=kiosk -c ${westonIni}";
    };

    systemd.services.display-manager.environment = {
      QT_QPA_PLATFORMTHEME = "generic";
      XDG_DATA_DIRS = "/run/current-system/sw/share";
      XCURSOR_PATH = iconsDir;
      XCURSOR_THEME = cursor.theme;
      XCURSOR_SIZE = toString cursor.size;
    };

    # The Ryoku theme is the greeter; catppuccin's SDDM theme would replace it.
    catppuccin.sddm.enable = false;

    system.activationScripts.ryokuFingerprintFixes.text = ''
      # 1. Lock screen PAM service with the fingerprint reader
      for p in /home/jampyvi/.local/share/quickshell-lockscreen/assets/pam /home/jampyvi/.local/share/ryoku/qylock-next/lockscreen/assets/pam; do
        if [ -d "$p" ]; then
          install -m 0600 -o jampyvi -g users ${ryokuLockPam} "$p/ryoku-lock"
        fi
      done

      # 2. Fingerprint login and Wayland cursor hover in the SDDM theme
      ${pkgs.python3}/bin/python3 ${./sddm-theme-patch.py} \
        /var/lib/ryoku/sddm-theme/Main.qml \
        /home/jampyvi/.local/share/qylock/themes/clockwork/orbital/Main.qml

      # 3. Cursor fallbacks in the sddm user's home
      mkdir -p /var/lib/sddm/.icons/default /var/lib/sddm/.local/share/icons
      install -m 0644 ${cursorIndexTheme} /var/lib/sddm/.icons/default/index.theme
      ln -sfn ${iconsDir}/${cursor.theme}/cursors /var/lib/sddm/.icons/default/cursors
      ln -sfn ${iconsDir}/${cursor.theme} /var/lib/sddm/.icons/${cursor.theme}
      ln -sfn ${iconsDir}/${cursor.theme} /var/lib/sddm/.local/share/icons/${cursor.theme}
      chown -R sddm:sddm /var/lib/sddm/.icons /var/lib/sddm/.local/share/icons 2>/dev/null || true
      chmod -R a+rX /var/lib/sddm/.icons /var/lib/sddm/.local/share/icons 2>/dev/null || true
    '';
  };
}
