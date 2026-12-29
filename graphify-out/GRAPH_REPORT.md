# Graph Report - dotfiles  (2026-12-25)

## Corpus Check
- 51 files · ~15,435 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 75 file(s) not represented in the graph (top: (none) 20, .toml 12, .nix 11)
- WARNING: 75 of 130 files seen (58%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 157 nodes · 148 edges · 44 communities (10 shown, 34 thin omitted)
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.99)
- Token cost: 16,018 input · 1,851 output

## Graph Freshness
- Built from commit: `6ba53605`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Yazi fuzzy-finder plugin
- Bootstrap and install scripts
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
- Usage
- full-border.yazi
- smart-paste.yazi
- AGENTS.md
- README.md

## God Nodes (most connected - your core abstractions)
1. `bootstrap.sh script` - 7 edges
2. `fetch()` - 5 edges
3. `Usage` - 4 edges
4. `full-border.yazi` - 4 edges
5. `smart-paste.yazi` - 4 edges
6. `M:entry()` - 3 edges
7. `M:peek()` - 3 edges
8. `entry()` - 3 edges
9. `nix/home.nix` - 3 edges
10. `log()` - 2 edges

## Surprising Connections (you probably didn't know these)
- `bootstrap.sh script` --calls--> `apply-screen-toolkit-patch.sh script`  [EXTRACTED]
  bootstrap.sh → system/apply-screen-toolkit-patch.sh
- `bootstrap.sh script` --calls--> `build-niri-patched.sh script`  [EXTRACTED]
  bootstrap.sh → system/build-niri-patched.sh
- `bootstrap.sh script` --calls--> `install.sh script`  [EXTRACTED]
  bootstrap.sh → install.sh
- `fr.yazi` --references--> `fg.yazi`  [INFERRED]
  .config/yazi/plugins/fr.yazi/README.md → .config/yazi/plugins/fg.yazi/README.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Yazi Plugin Ecosystem** — yazi_plugins_fg, yazi_plugins_fr, yazi_plugins_git, yazi_plugins_piper, yazi_plugins_smart_enter, yazi_plugins_toggle_pane [INFERRED 0.80]
- **Desktop Environment Stack** — niri, noctalia, herdr [INFERRED 1.00]
- **Nix Configuration Flow** — flake_nix, nix_home_nix, nix_modules_packages_nix, nix_modules_dotfiles_nix [INFERRED 1.00]

## Communities (44 total, 34 thin omitted)

### Community 0 - "Yazi fuzzy-finder plugin"
Cohesion: 0.19
Nodes (5): fail(), M:entry(), M:layout(), M:new(), splitAndGetNth()

### Community 1 - "Bootstrap and install scripts"
Cohesion: 0.21
Nodes (9): die(), log(), bootstrap.sh script, warn(), PATH, install.sh script, apply-screen-toolkit-patch.sh script, PATH (+1 more)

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

### Community 39 - "Usage"
Cohesion: 0.33
Nodes (5): Gallery, Step 1: Install the Flavor, Step 2: Configure theme.toml, Step 3: Add Icon Colors (Optional), Usage

### Community 40 - "full-border.yazi"
Cohesion: 0.40
Nodes (4): full-border.yazi, Installation, License, Usage

### Community 41 - "smart-paste.yazi"
Cohesion: 0.40
Nodes (4): Installation, License, smart-paste.yazi, Usage

### Community 43 - "README.md"
Cohesion: 0.29
Nodes (7): flake.nix, Herdr, Niri, nix/home.nix, nix/modules/dotfiles.nix, nix/modules/packages.nix, Noctalia

## Knowledge Gaps
- **17 isolated node(s):** `PATH`, `colors`, `colors`, `PATH`, `flake.nix` (+12 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 91 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **34 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **What connects `PATH`, `colors`, `colors` to the rest of the system?**
  _17 weakly-connected nodes found - possible documentation gaps or missing edges._