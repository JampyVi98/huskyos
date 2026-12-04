# Opt-in services shared by any host, toggled with `husky.services.<name>.enable`.
{
  imports = [
    ./octoprint.nix
    ./pihole.nix
    ./ssh.nix
    ./virtualization.nix
  ];
}
