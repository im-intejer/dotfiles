{config, pkgs, ...}:
{
  services.ollama = {
    enable = true;
    # loadModels = [ "huihui_ai/Qwen3.6-abliterated:35b" ];
  };
}
