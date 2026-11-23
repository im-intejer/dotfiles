{ config, pkgs, ... }:
{
  services.ollama = {
    enable = true;
    # loadModels = [ "huihui_ai/Qwen3.6-abliterated:35b" ];
  };

  services.tailscale.serve = {
    enable = true;

    services = {
      ollama = {
        endpoints = {
          "tcp:11434" = "http://localhost:11434";
        };
        advertised = true;
      };
    };
  };
}
