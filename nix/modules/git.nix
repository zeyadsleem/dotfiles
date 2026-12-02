{
  ...
}:
{
  # Written directly instead of through programs.git: that module force-adds
  # pkgs.git to home.packages (a second git next to the pacman one) and pins a
  # gpg from the Nix store. Here the pacman git stays the only copy, and the
  # config is a plain file.
  home.file.".config/git/config".text = ''
    [branch]
    	sort = "-committerdate"

    [commit]
    	verbose = true

    [core]
    	editor = "$EDITOR"
    	pager = "delta"

    [delta]
    	features = "side-by-side line-numbers"
    	navigate = true
    	syntax-theme = "Dracula"

    [diff]
    	algorithm = "histogram"
    	colorMoved = "zebra"

    [fetch]
    	prune = true

    [init]
    	defaultBranch = "main"

    [merge]
    	conflictStyle = "zdiff3"

    [pull]
    	rebase = true

    [push]
    	autoSetupRemote = true
    	followTags = true

    [rebase]
    	autoStash = true
    	autosquash = true

    [rerere]
    	enabled = true

    [user]
    	email = "zeyadsleem1@gmail.com"
    	name = "zeyad sleem"
  '';
}
