# Settings shared by NixOS and macOS (nix-darwin) machines.
{ flake, lib, ... }:
{
  imports = import (flake.inputs.self + /lib/autoload.nix) lib ./.;
}
