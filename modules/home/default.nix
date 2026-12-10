# A module that automatically imports everything else in the parent folder.
{ lib, ... }: {
  # imports =
  #   with builtins;
  #   map (fn: ./${fn}) (filter (fn: fn != "default.nix") (attrNames (readDir ./.)));

  imports = lib.mapAttrsToList (filename: _: ./${filename}) (
    lib.filterAttrs (
      filename: kind: filename != "default.nix" && (kind == "directory" || lib.hasSuffix ".nix" filename)
    ) (builtins.readDir ./.)
  );
}
