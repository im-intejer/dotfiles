{ pkgs, ... }: {
  services.llama-cpp = {
    enable = true;
    openFirewall = true;
    settings = {
      port = 8008;
      models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" {
        "LFM3-Omni-2B" = {
          hf-repo = "LiquidAI/LFM3-Omni-2B-GGUF";
          hf-file = "LFM3-Omni-2B-Q4_K_M.gguf";
          alias = "LiquidAI/LFM3-Omni-2B-GGUF";
        };
      };
    };
  };
}
