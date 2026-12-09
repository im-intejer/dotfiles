# Shells. zsh is the default on macOS, bash is kept for compatibility.
{ pkgs, ... }:
{
  programs = {
    bash.enable = true;

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      enableCompletion = true;
      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";

        plugins = [
          "git"
          "sudo"
          "extract"
          "colored-man-pages"
          "history-substring-search"
        ];

        extraConfig = ''
          zstyle ':omz:update' mode disabled
          DISABLE_UNTRACKED_FILES_DIRTY="true"
        '';
      };

      plugins = [
        {
          name = "zsh-nix-shell";
          src = pkgs.zsh-nix-shell;
          file = "share/zsh-nix-shell/nix-shell.plugin.zsh";
        }
        {
          name = "fzf-tab";
          src = pkgs.zsh-fzf-tab;
          file = "share/fzf-tab/fzf-tab.plugin.zsh";
        }
      ];

      # Add your own startup code with `initContent`, `envExtra` or `profileExtra`.
    };

    # Type `z <pattern>` to jump to a directory you have visited before.
    zoxide.enable = true;
  };
}
