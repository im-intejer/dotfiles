# Settings specific to this one machine, an Intel MacBook with Broadcom Wi-Fi.
# Reusable pieces live in /modules/nixos/ and the hardware scan lives in ./hardware-configuration.nix
# Options are documented in configuration.nix(5) and at https://search.nixos.org/options
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Broadcom Wi-Fi and Apple hardware support. This lives here and not in the generated
  # hardware file, which nixos-generate-config may overwrite.
  boot = {
    kernelModules = [
      "wl"
      "applesmc"
      "coretemp"
    ];
    extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
    blacklistedKernelModules = [
      "b43"
      "bcma"
      "brcmsmac"
      "ssb"
    ];
  };
  services.mbpfan = {
    enable = true;
    aggressive = true;
  };

  # The Broadcom driver and firmware are unfree.
  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;
  # broadcom-sta is marked insecure
  nixpkgs.config.allowInsecurePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "broadcom-sta" # aka wl
    ];

  # UEFI boot loader
  boot.loader = {
    systemd-boot.enable = true;
    efi = {
      canTouchEfiVariables = true;

    };
  };

  networking = {
    hostName = "fox";
    networkmanager = {
      enable = true;
      wifi = {
        backend = "wpa_supplicant";
        powersave = false;
      };
    };
    # The Wi-Fi interface of this machine
    useDHCP = false;
    interfaces.wlp3s0.useDHCP = true;
  };
  services.resolved.enable = true;

  # Do not hold up boot while waiting for the network.
  systemd.services.NetworkManager-wait-online.enable = false;

  time.timeZone = "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";

  # Extra groups for the main user. The account itself comes from `myusers`.
  users.users.upwrd.extraGroups = [
    "networkmanager"
    "wheel"
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  # Leave this at the release of the first install. Read `man configuration.nix` before changing it.
  system.stateVersion = "20.09";
}
