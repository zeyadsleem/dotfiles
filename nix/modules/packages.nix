{ pkgs, ... }:
{
  home.packages = with pkgs; [
    git
    neovim
    nil
    nixfmt
    statix
    ripgrep
    fd
    zoxide
    eza
    bat
    libnotify
    lazygit
    delta
    jq
    htop
    btop
    tree
    unzip
    ffmpeg
    yt-dlp
    mypy
    traceroute
    yq-go

    # Screen Toolkit (Noctalia plugin): OCR with English + Arabic, recording,
    # and the "trans" helper for translation of OCR results.
    (tesseract.override { enableLanguages = [ "eng" "ara" ]; })
    wl-screenrec
    translate-shell
  ];
}
