lib: dir:
lib.pipe (builtins.readDir dir) [
  (lib.filterAttrs (
    name: kind:
    name != "default.nix"
    && !lib.hasPrefix "_" name
    && !lib.hasPrefix "." name
    && (kind == "directory" || lib.hasSuffix ".nix" name)
  ))
  (lib.mapAttrsToList (name: _: dir + "/${name}"))
]
