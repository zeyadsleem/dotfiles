{ pkgs, ... }:
{
  # Only tools that are NOT already installed by pacman. Anything present in
  # system/pkglist.txt stays on pacman: a second copy in the Nix profile would
  # just shadow it in PATH (both binaries would be installed and one dead).
  home.packages = with pkgs; [
    neovim
    nil
    nixfmt
    statix
    fd
    zoxide
    eza
    bat
    lazygit
    delta
    jq
    htop
    btop
    tree
    unzip
    ncdu
    yt-dlp
    mypy
    traceroute
    yq-go

    # Screen Toolkit (Noctalia plugin): OCR with English + Arabic, recording,
    # and the "trans" helper for translation of OCR results.
    (tesseract.override { enableLanguages = [ "eng" "ara" ]; })
    wl-screenrec
    translate-shell

    # Optional dependency of the Noctalia phone-connect plugin: mounts a paired
    # KDE Connect phone over SFTP to browse its files.
    sshfs
  ];
}
