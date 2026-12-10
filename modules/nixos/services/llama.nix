{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.me.services.llama;
  port = 8008;

  hf = repo: file: {
    hf-repo = repo;
    hf-file = file;
  };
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
        inherit port;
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

          "LFM3-Omni-2B" = hf "LiquidAI/LFM3-Omni-2B-GGUF" "LFM3-Omni-2B-Q4_K_M.gguf";

          "Phi-4-mini-instruct" = hf "unsloth/Phi-4-mini-instruct-GGUF" "Phi-4-mini-instruct-Q4_K_M.gguf";

          "Qwen3.5-9B-Heretic" =
            hf "mradermacher/DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic-GGUF" "DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic.Q4_K_M.gguf";

          "Nemotron-3.5-Bolt-E4B" =
            hf "nvidia/NVIDIA-Nemotron-3.5-Bolt-E4B-4GB" "Nemotron-3.5-Bolt-E4B-Q4_K_M.gguf";

          "Qwen3.5-4B" = hf "unsloth/Qwen3.5-4B-GGUF" "Qwen3.5-4B-Q4_K_M.gguf";
        };
      };
    };

    me.proxy.services.llama = port;
  };
}
