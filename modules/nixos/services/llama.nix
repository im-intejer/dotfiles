{
  config,
  flake,
  lib,
  pkgs,
  ...
}:
let
  mkService = import (flake.self + /lib/mkService.nix) lib;
  cfg = config.me.services.llama;
  port = 8008;

in
mkService config
  {
    name = "llama";
    description = "llama.cpp AI server";
    inherit port;
    options.models = lib.mkOption {
      default = { };
      description = "Models to serve, keyed by the name shown in the API.";
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            repo = lib.mkOption { type = lib.types.str; };
            file = lib.mkOption { type = lib.types.str; };
          };
        }
      );
    };
  }

  {
    services.llama-cpp = {
      enable = true;
      package = pkgs.llama-cpp; # -vulkan doesn't work as well;
      settings = {
        # Loopback only. Caddy is the way in.
        host = "127.0.0.1";
        inherit port;
        models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" (
          {
            "*" = {
              threads = 6;
              threads-batch = 6;
              batch-size = 512;
              ubatch-size = 256;
              flash-attn = "on";
              cache-type-k = "q8_0";
              cache-type-v = "q8_0";
              # n-gpu-layers = 2;
            };
          }
          // lib.mapAttrs (_: m: {
            hf-repo = m.repo;
            hf-file = m.file;
          }) cfg.models
        );

      };
    };

  }
