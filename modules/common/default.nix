# Settings shared by NixOS and macOS (nix-darwin) machines.
{ ... }:
{
  imports = [
    ./myusers.nix
  ];
}
