{
  perSystem = { pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      name = "dotfiles";
      meta.description = "Shell environment for modifying this Nix configuration";
      packages = with pkgs; [
        just
        nixd
        nil
      ];
    };
  };
}
