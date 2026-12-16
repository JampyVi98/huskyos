{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.husky.desktop;
in {
  config = lib.mkIf cfg.enable {
    security.polkit.enable = true;

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "net.reactivated.fprint.device.enroll" &&
            subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';

    # The agent runs only as this user unit. polkit_gnome is deliberately not
    # in environment.systemPackages: the package ships an XDG autostart entry
    # that starts a second agent next to this unit, and one of the two then
    # fails with "An authentication agent already exists for the given
    # subject". ExecStart references the package, so it stays installed.
    systemd.user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = ["graphical-session.target"];
      wants = ["graphical-session.target"];
      after = ["graphical-session.target"];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
  };
}
