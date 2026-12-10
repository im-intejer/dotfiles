{ lib, ... }:

let
  flattenBinds =
    prefix: set:
    lib.concatMapAttrs (
      name: value:
      let
        newPrefix = if prefix == "" then name else "${prefix}+${name}";
        isBranch = builtins.isAttrs value && lib.any builtins.isAttrs (builtins.attrValues value);
      in
      if isBranch then
        flattenBinds newPrefix value
      else
        { ${newPrefix} = value; }
    ) set;
in
flattenBinds

#  "" {
#   Mod = {
#     "Space" = {
#       a = 0;
#       b = 0;
#     };
#     "Shift" = {
#       "Slash" = {
#         a = 1;
#       };
#     };
#     "V" = {
#       a = 2;
#     };
#   };
# }



