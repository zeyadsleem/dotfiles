{ config, luciole, pkgs, ... }:

{
  # Single source of truth for the repo location: derived from the configured
  # home directory (the repo is always cloned at ~/dotfiles).
  _module.args.dotfilesDir = config.home.homeDirectory + "/dotfiles";

  home = {
    username = "zeyad";
    homeDirectory = "/home/zeyad";
    stateVersion = "24.05";
  };

  imports = [
    luciole.homeModules.default
    ./modules/packages.nix
    ./modules/kdeconnect.nix
    ./modules/git.nix
    ./modules/direnv.nix
    ./modules/zsh.nix
    ./modules/kitty.nix
    ./modules/konsole.nix
    ./modules/yazi.nix
    ./modules/dotfiles.nix
  ];

  programs.home-manager.enable = true;

  # man-db and shared-mime-info come from pacman. Home Manager also installs
  # its own copies into home.packages, and those shadowed /usr/bin. Drop the
  # binaries only: Home Manager still links the man pages of the Nix packages
  # into the profile, which .zshrc puts on MANPATH, and pacman's shared-mime-info
  # already maintains the MIME database.
  programs.man.package = null;
  xdg.mime.enable = false;

  # Upstream links libglvnd without shipping an EGL vendor config, so on a
  # non-NixOS host the loader finds no driver ("eglGetDisplay failed") and the
  # window never appears. Point it at mesa's vendor file explicitly.
  programs.luciole = {
    enable = true;
    package =
      luciole.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
        (old: {
          buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.mesa ];
          postFixup = (old.postFixup or "") + ''
            wrapProgram "$out/bin/luciole" \
              --set __EGL_VENDOR_LIBRARY_FILENAMES "${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json"
          '';
        });
  };
}
