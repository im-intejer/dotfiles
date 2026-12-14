_: {
  # https://nixos.asia/en/direnv
  programs.direnv = {
    enable = true;
    nix-direnv = {
      enable = true;
    };
    enableZshIntegration = true;
    config.global = {
      # Make direnv messages less verbose
      hide_env_diff = true;
    };
  };
}
