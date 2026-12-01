{ pkgs, ... }: {
  services = {
    llama-cpp = {
      enable = true;
      openFirewall = true;
      settings = {
        host = "0.0.0.0";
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
