{
  lib,
  osConfig ? null,
  ...
}:
{
  # Garbage collect the Nix store.
  # Machines that set `me.server.enable` run a system level collector instead and turn this off.
  nix.gc = {
    automatic = lib.mkDefault (osConfig == null);

    options = "--delete-older-than 14d";
  };
}
