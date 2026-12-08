{ config, lib, pkgs, ... }:
let
  cfg = config.me.services.llama;
in
{
  options.me.services.llama.enable = lib.mkEnableOption "llama.cpp server";

  config = lib.mkIf cfg.enable {
    hardware.graphics.enable = true;

    services.llama-cpp = {
      enable = true;
      package = pkgs.llama-cpp; # -vulkan doesn't work as well;
      settings = {
        # Loopback only. Caddy is the way in.
        host = "127.0.0.1";
        port = 8008;
        models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" {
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

          "LFM3-Omni-2B" = {
            hf-repo = "LiquidAI/LFM3-Omni-2B-GGUF";
            hf-file = "LFM3-Omni-2B-Q4_K_M.gguf";
          };

          "Phi-4-mini-instruct" = {
            hf-repo = "unsloth/Phi-4-mini-instruct-GGUF";
            hf-file = "Phi-4-mini-instruct-Q4_K_M.gguf";
          };

          "Qwen3.5-9B-Heretic" = {
            hf-repo = "mradermacher/DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic-GGUF";
            hf-file = "DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic.Q4_K_M.gguf";
          };

          "Nemotron-3.5-Bolt-E4B" = {
            hf-repo = "nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB";
            hf-file = "Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf";
          };

          "Qwen3.5-4B" = {
            hf-repo = "unsloth/Qwen3.5-4B-GGUF";
            hf-file = "Qwen3.5-4B-Q4_K_M.gguf";
          };
        };
      };
    };

    me.proxy.services.llama = 8008;
  };
}
