{
  # Rashin answers through Prowl's model gateway on 127.0.0.1:8788, and the
  # Hermes agent is routed through it. Ryoku ships the `prowl` binary but its
  # NixOS port installs no user unit, so Rashin's startGateway falls back to a
  # `systemctl --user start ryoku-prowl.service` that fails and nothing brings
  # the gateway up at login. This unit carries the exact name Rashin looks for,
  # so its own start path and the login path converge on one service.
  systemd.user.services.ryoku-prowl = {
    Unit = {
      Description = "Prowl model gateway for the Ryoku Rashin agent";
      After = [ "default.target" ];
    };

    Install.WantedBy = [ "default.target" ];

    Service = {
      # `prowl gateway up` daemonizes and returns, so the unit stays active
      # while the detached gateway process owns the port.
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "/run/current-system/sw/bin/prowl gateway up";
      ExecStop = "/run/current-system/sw/bin/prowl gateway down";
    };
  };
}
