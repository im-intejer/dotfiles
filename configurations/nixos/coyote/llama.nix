{ pkgs, ... }: {
  hardware.graphics.enable = true;
  services = {
    llama-cpp = {
      enable = true;
      openFirewall = true;
      # Use pkgs.llama-cpp-vulkan if you want to offload layers to the Intel UHD 630 iGPU
      package = pkgs.llama-cpp-vulkan;
      settings = {
        host = "0.0.0.0";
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
            n-gpu-layers = 99;
          };

          "LFM3-Omni-2B" = {
            hf-repo = "LiquidAI/LFM3-Omni-2B-GGUF";
            hf-file = "LFM3-Omni-2B-Q4_K_M.gguf";
            # alias = "LiquidAI/LFM3-Omni-2B";
          };

          "Phi-4-mini-instruct" = {
            hf-repo = "unsloth/Phi-4-mini-instruct-GGUF";
            hf-file = "Phi-4-mini-instruct-Q4_K_M.gguf";
            # alias = "unsloth/Phi-4-mini-instruct";
          };

          "Qwen3.5-9B-Heretic" = {
            hf-repo = "mradermacher/DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic-GGUF";
            hf-file = "DeepSeek-V4-Pro-Qwen3.5-9B-UNCENSORED-heretic.Q4_K_M.gguf";
            # alias = "Qwen3.5-9B-Heretic";
          };

        };
      };
    };

    tailscale.serve = {
      enable = true;

      services = {
        llama = {
          endpoints = {
            "tcp:8008" = "http://localhost:8008";
          };
          advertised = true;
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 8008 ];
}
