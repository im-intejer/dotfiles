{ ... }: {
  programs.kitty = {
    # Apps and helpers the desktop expects.
    enable = true;
    extraConfig = ''
      include themes/noctalia.conf
    '';

    settings = {
      background_opacity = "0.85";
      background_blur = "32";
    };
  };
}
