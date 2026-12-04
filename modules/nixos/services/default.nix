# Opt-in services shared by any host, toggled with `husky.services.<name>.enable`.
{
  imports = [
    ./donetick.nix
    ./octoprint.nix
    ./pihole.nix
    ./ssh.nix
    ./virtualization.nix
  ];
}
