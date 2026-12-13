{ pkgs, ... }: {
  # UEFI boot loader
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";

  nix = {
    # Disk hygiene. System level, so it runs without anyone being logged in.
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  environment.systemPackages = with pkgs; [
    vim
    git
    nixd
    kitty.terminfo
  ];
}
