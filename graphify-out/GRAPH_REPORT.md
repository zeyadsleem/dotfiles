# Graph Report - dotfiles  (2026-12-18)

## Corpus Check
- Corpus is ~13,523 words - fits in a single context window. You may not need a graph.

## Summary
- 115 nodes · 99 edges · 39 communities (7 shown, 32 thin omitted)
- Extraction: 86% EXTRACTED · 14% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.99)
- Token cost: 16,018 input · 1,851 output

## Community Hubs (Navigation)
- Yazi fuzzy-finder plugin
- Bootstrap and install scripts
- Nix flake and Home Manager
- Yazi git integration
- Yazi piper previewer
- Yazi toggle-pane plugin
- Konsole palette hook
- Neovim colorscheme
- Yazi theme hook
- OpenCode project config
- Kitty live colors hook
- Greeter setup
- Force suspend script
- Yazi search plugins
- Yazi configuration
- Yazi git docs
- Yazi piper docs
- Yazi smart-enter docs
- Yazi toggle-pane docs

## God Nodes (most connected - your core abstractions)
1. `bootstrap.sh script` - 6 edges
2. `fetch()` - 5 edges
3. `M:entry()` - 3 edges
4. `M:peek()` - 3 edges
5. `entry()` - 3 edges
6. `nix/home.nix` - 3 edges
7. `konsole-palette.sh script` - 2 edges
8. `rgb()` - 2 edges
9. `hl()` - 2 edges
10. `apply()` - 2 edges

## Surprising Connections (you probably didn't know these)
- `bootstrap.sh script` --calls--> `apply-screen-toolkit-patch.sh script`  [EXTRACTED]
  bootstrap.sh → system/apply-screen-toolkit-patch.sh
- `bootstrap.sh script` --calls--> `install.sh script`  [EXTRACTED]
  bootstrap.sh → install.sh
- `fr.yazi` --references--> `fg.yazi`  [INFERRED]
  .config/yazi/plugins/fr.yazi/README.md → .config/yazi/plugins/fg.yazi/README.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Desktop Environment Stack** — niri, noctalia, herdr [INFERRED 1.00]
- **Nix Configuration Flow** — flake_nix, nix_home_nix, nix_modules_packages_nix, nix_modules_dotfiles_nix [INFERRED 1.00]
- **Yazi Plugin Ecosystem** — yazi_plugins_fg, yazi_plugins_fr, yazi_plugins_git, yazi_plugins_piper, yazi_plugins_smart_enter, yazi_plugins_toggle_pane [INFERRED 0.80]

## Communities (39 total, 32 thin omitted)

### Community 0 - "Yazi fuzzy-finder plugin"
Cohesion: 0.19
Nodes (5): fail(), M:entry(), M:layout(), M:new(), splitAndGetNth()

### Community 1 - "Bootstrap and install scripts"
Cohesion: 0.29
Nodes (7): die(), log(), bootstrap.sh script, warn(), PATH, install.sh script, apply-screen-toolkit-patch.sh script

### Community 2 - "Nix flake and Home Manager"
Cohesion: 0.29
Nodes (7): flake.nix, Herdr, Niri, nix/home.nix, nix/modules/dotfiles.nix, nix/modules/packages.nix, Noctalia

### Community 4 - "Yazi git integration"
Cohesion: 0.48
Nodes (5): bubble_up(), fetch(), match(), propagate_down(), root()

### Community 5 - "Yazi piper previewer"
Cohesion: 0.60
Nodes (3): fail(), M.format(), M:peek()

### Community 6 - "Yazi toggle-pane plugin"
Cohesion: 0.60
Nodes (3): entry(), eq(), get()

### Community 8 - "Konsole palette hook"
Cohesion: 0.67
Nodes (3): colors, rgb(), konsole-palette.sh script

## Knowledge Gaps
- **16 isolated node(s):** `colors`, `colors`, `PATH`, `flake.nix`, `nix/modules/packages.nix` (+11 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 67 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **32 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What connects `colors`, `colors`, `PATH` to the rest of the system?**
  _16 weakly-connected nodes found - possible documentation gaps or missing edges._