# AGENTS.md

Personal dotfiles managed by Nix (`flake.nix`) and Home Manager.

**Apply changes:** edit the tracked files, then run `./install.sh` (or
`nix run .#home-manager -- switch --flake '.#zeyad'`). Roll back a bad switch
with `home-manager switch --rollback`.

## graphify

This project has a knowledge graph at `graphify-out/` with cross-file
relationships and community structure.

- Before grepping the repo, query the graph with `graphify query "<question>"`
  or use terse lookups: `graphify def NAME`, `graphify callers NAME`,
  `graphify outline FILE`, `graphify explain NAME`, `graphify path A B`.
- For broad context, read `graphify-out/GRAPH_REPORT.md` or open
  `graphify-out/graph.html`.
- After changing tracked files, refresh the graph with `graphify update .`
  (or run the `graphify` skill with `--update`).
- Keep the shared outputs (`graph.json`, `GRAPH_REPORT.md`, `graph.html`),
  but never commit `graphify-out/cache/` or the machine-local
  `.graphify_python` / `.graphify_root` files.
