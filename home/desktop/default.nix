# Graphical session: identity, user services and the theming pieces that
# Ryoku leaves to Home Manager.
{
  imports = [
    ./cursor.nix
    ./gtk.nix
    ./qt.nix
    ./session.nix
    ./xdg.nix
  ];
}
