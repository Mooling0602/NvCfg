vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme

-- base46 writes the highlight caches above, but its NvChad spec only runs them
-- from `build`, which lazy executes when the plugin is installed or updated.
-- A fresh data directory therefore reaches the dofiles below with no cache at
-- all, and the build step itself cannot help: NvChad's `nvconfig` module is not
-- on the runtimepath yet at that point. Generating them here runs after
-- lazy.setup, so the theme is known, and it costs a handful of small files.
pcall(function()
  require("base46").load_all_highlights()
end)

dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
