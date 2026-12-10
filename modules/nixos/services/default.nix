# Every service module, each behind its own `me.services.<name>.enable` switch.
# The list is explicit on purpose, so a half finished experiment in this folder
# cannot break every host.
{
  imports = [
    ./tailscale.nix
    ./pihole.nix
    ./llama.nix
    ./samba.nix
    ./navidrome.nix
    ./proxy.nix
  ];
}
