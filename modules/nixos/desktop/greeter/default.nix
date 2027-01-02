# Login screen for the Ryoku desktop on this NVIDIA machine.
#
# Ryoku's greeter compositor (weston kiosk running SDDM's Ryoku theme) is kept,
# with the fixes it needs here. Every monitor stays lit: the M27F carries a KVM
# and the HYTE's touchscreen drops off the bus when its panel goes dark.
# - ./ryoku-greeter.patch: probe monitors through libdrm's "nvidia-drm" name.
#   The kernel driver is "nvidia", so Ryoku's probe failed and it fell back to
#   plain weston, which drops the login on whichever monitor comes up first.
# - ./weston-greeter.patch, for a weston used only here. Weston starts the
#   pointer on the leftmost monitor and draws no cursor where no window is, so
#   the kiosk shell moves it onto the pinned monitor, when the login maps and
#   when a mouse shows up later (the M27F's USB hub comes up late after boot).
#   And a client that creates its wl_pointer after getting pointer focus got
#   enter with serial 0, on which Qt sets no cursor.
# - GreeterEnvironment, which Ryoku writes to /etc/sddm.conf.d on other
#   distributions but not on NixOS: the cursor theme, and file reads for the
#   theme's translations.
# The wrapper mirrors Ryoku's own (nix/modules/ryoku.nix, ryokuGreeter).
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.husky.desktop.greeter;
  inherit (config.services.xserver) xkb;

  weston = pkgs.weston.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./weston-greeter.patch];
  });

  greeterScript = pkgs.runCommandLocal "ryoku-greeter-script" {} ''
    cp ${inputs.ryoku}/ryoku/lockscreen/sddm/ryoku-greeter $out
    chmod u+w $out
    patch --fuzz=0 --no-backup-if-mismatch $out ${./ryoku-greeter.patch}
  '';

  keyboard = pkgs.writeText "ryoku-greeter-keyboard.conf" ''
    Option "XkbLayout" "${xkb.layout}"
    Option "XkbVariant" "${xkb.variant}"
    Option "XkbOptions" "${xkb.options}"
  '';

  greeter = pkgs.writeShellScript "ryoku-greeter" ''
    export PATH=${lib.makeBinPath [
      weston
      pkgs.libdrm
      pkgs.coreutils
      pkgs.gawk
      pkgs.getent
      pkgs.gnugrep
      pkgs.gnused
      pkgs.systemd
      pkgs.util-linux
    ]}
    export RYOKU_GREETER_KB_CONF=${keyboard}
    export RYOKU_GREETER_MESA_EGL=/run/opengl-driver/share/glvnd/egl_vendor.d/50_mesa.json
    export XCURSOR_PATH=/run/current-system/sw/share/icons
    # SDDM waits 15 seconds for the greeter, so stay well below that.
    udevadm settle --timeout=8 || true
    exec ${pkgs.bash}/bin/bash ${greeterScript} "$@"
  '';
in {
  options.husky.desktop.greeter.primary = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "DP-1";
    description = "Connector the login screen is pinned to; the pointer starts there.";
  };

  config = lib.mkIf config.husky.desktop.ryoku.enable {
    services.displayManager.sddm = {
      # Beats Ryoku's mkOverride 900 default.
      wayland.compositorCommand = toString greeter;
      # Ryoku's value (ryoku/cli/internal/doctor/doctor.go), plus the icon path.
      settings.General.GreeterEnvironment = lib.concatStringsSep "," [
        "QT_QPA_PLATFORM=wayland"
        "XCURSOR_PATH=/run/current-system/sw/share/icons"
        "XCURSOR_THEME=Bibata-Modern-Ice"
        "XCURSOR_SIZE=24"
        "QML_XHR_ALLOW_FILE_READ=1"
      ];
    };

    # Read by Ryoku's greeter script to pick the login monitor.
    environment.etc."ryoku/greeter.conf" = lib.mkIf (cfg.primary != null) {
      text = "PRIMARY=${cfg.primary}\n";
    };
  };
}
