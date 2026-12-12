{ lib, flake, ... }:
{
  imports = import (flake.inputs.self + /lib/autoload.nix) lib ./.;
}
