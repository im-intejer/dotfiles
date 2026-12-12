# A module that autoloads all of its sibling files
{ lib, flake, ... }:
{
  imports = import (flake.inputs.self + /lib/autoload.nix) lib ./.;
}
