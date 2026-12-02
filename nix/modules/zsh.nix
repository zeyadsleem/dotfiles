{ config, dotfilesDir, lib, pkgs, ... }:
let
  # Plugins are pinned by flake.lock instead of `git clone` at install time.
  # The symlinks keep the historical `$ZSH_PLUGIN_DIR/<owner>---<repo>` layout
  # and the `~/powerlevel10k` path, so .zshrc needs no changes.
  pluginSources = {
    "Aloxaf---fzf-tab" = "${pkgs.zsh-fzf-tab}/share/fzf-tab";
    "zsh-users---zsh-autosuggestions" =
      "${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions";
    "zdharma-continuum---fast-syntax-highlighting" =
      "${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting";
  };
in
{
  # .zshrc is the single source of truth for interactive shell config
  # (aliases, functions, plugins, prompt, keybindings). .p10k.zsh remains
  # separate because it is a large generated Powerlevel10k config.
  home.file =
    {
      ".zshrc" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.zshrc";
      };
      ".p10k.zsh" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.p10k.zsh";
      };
      "powerlevel10k" = {
        source = "${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k";
      };
    }
    // lib.mapAttrs' (
      name: path:
      lib.nameValuePair ".local/share/zinit/plugins/${name}" { source = path; }
    ) pluginSources;
}
