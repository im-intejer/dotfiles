{ config, lib, ... }: {
  options.me.pubkeys = {
    ssh = lib.mkOption {
      type = lib.types.str;
      default = "";
      example = "AAAAAAAAAAAAAAAAAAAAA";
      description = "SSH public key of this machine";
    };
  };
  config = {
    me.pubkeys = {
      ssh = lib.mkDefault "";
    };
  };

}
