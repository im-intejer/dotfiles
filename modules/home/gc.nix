{ lib, ... }:
{
  # Garbage collect the Nix store.
  # Machines that set `me.server.enable` run a system level collector instead and turn this off.
  nix.gc = {
    automatic = lib.mkDefault true;
    options = "--delete-older-than 14d";
  };
}
