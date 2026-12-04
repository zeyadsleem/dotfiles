-- Heavy / generated paths that should never show up in file or grep pickers.
-- Shared by every source so search stays fast across JS, Go, Python and Rust projects.
local exclude = {
  -- Javascript / Typescript
  "node_modules",
  ".pnpm-store",
  ".yarn",
  ".next",
  ".nuxt",
  ".svelte-kit",
  ".turbo",
  ".output",
  "dist",
  "build",
  "out",
  "coverage",
  "*.min.js",
  "*.min.css",
  "*.map",
  "package-lock.json",
  "pnpm-lock.yaml",
  "yarn.lock",
  "bun.lock",
  "bun.lockb",
  -- Go
  "vendor",
  "go.sum",
  -- Python
  "__pycache__",
  "*.pyc",
  "*.pyo",
  ".venv",
  "venv",
  ".mypy_cache",
  ".pytest_cache",
  ".ruff_cache",
  ".tox",
  "*.egg-info",
  -- Rust / build artifacts
  "target",
  ".git",
  ".direnv",
  -- Logs / dumps
  "*.log",
}

return {
  "folke/snacks.nvim",

  -- The explorer is replaced by mini.files; keep the picker itself.
  keys = {
    { "<leader>e", false },
    { "<leader>E", false },
    { "<leader>fe", false },
    { "<leader>fE", false },
  },

  opts = {
    explorer = {
      enabled = false,
    },

    picker = {
      enabled = true,

      sources = {
        files = {
          hidden = true, -- Show dotfiles by default
          exclude = exclude,
        },
        grep = {
          exclude = exclude,
        },
        grep_word = {
          exclude = exclude,
        },
        explorer = {
          hidden = true,
          ignored = true,
          exclude = exclude,
        },
      },
    },

    scroll = {
      enabled = false,
    },

    dashboard = {
      preset = {
        header = require('custom.dashboard_art'),
      },
    },
  },
}
