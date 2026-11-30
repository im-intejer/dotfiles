{pkgs, ...}: {
  services.llama-cpp = {
    enable = true;
    openFirewall = true;
   
    modelsPreset = {
      "LFM3-Omni-2B" = {
        hf-repo = "LiquidAI/LFM3-Omni-2B-GGUF";
        hf-file = "LFM3-Omni-2B-Q4_K_M.gguf";
        alias = "LiquidAI/LFM3-Omni-2B-GGUF";
      };
    };
  };
}
