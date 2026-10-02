-- NvChad extra configuration.
--
-- History: this file used to bootstrap the DankMaterialShell (DMS) matugen theme,
-- which required the `dms` binary on PATH and ~/.config/DankMaterialShell/settings.json.
-- The theme now comes from chadrc.lua (`M.base46.theme`), so Neovim works on any
-- desktop environment with no DMS installed.

local function theme_debug()
  local base46 = require("base46")
  local hl = vim.api.nvim_get_hl(0, { name = "Normal" })
  vim.print("--- theme debug ---")
  vim.print("colors_name:      " .. (vim.g.colors_name or "nil"))
  vim.print("current_theme:    " .. tostring(base46.current_theme))
  vim.print("vim.o.background: " .. vim.o.background)
  vim.print("transparency:     " .. tostring(base46.opts.transparency))
  vim.print("Normal.bg:        " .. tostring(hl.bg))
  vim.print("-------------------")
end
vim.api.nvim_create_user_command("ThemeDebug", theme_debug, {})

--- base_30 palette of the theme currently loaded by base46
local function current_palette()
  local base46 = require("base46")
  local theme = base46.current_theme and base46.theme_tables[base46.current_theme]
  return theme and theme.base_30 or nil
end

-- Pre-create backdrop highlight so it's ready before theme loads
vim.api.nvim_set_hl(0, "FloatBackdrop", { bg = "#000000", default = true })

local function fix_popup_colors()
  local c = current_palette()
  if not c then return end
  local popup_bg = c.black
  local border_fg = c.line

  vim.api.nvim_set_hl(0, "FloatBackdrop", { bg = "#000000" })
  vim.api.nvim_set_hl(0, "LazyBackdrop", { bg = "#000000" })
  vim.api.nvim_set_hl(0, "MasonBackdrop", { bg = "#000000" })

  for _, group in ipairs({
    "NormalFloat",
    "LazyNormal",
    "MasonNormal",
    "Pmenu",
    "CmpDoc",
    "CmpPmenu",
    "BlinkCmpDoc",
    "BlinkCmpMenu",
    "BlinkCmpSignatureHelp",
    "TelescopeNormal",
    "TelescopePrompt",
    "TelescopeResults",
    "TelescopePreview",
  }) do
    vim.api.nvim_set_hl(0, group, { bg = popup_bg })
  end

  -- Floating window borders
  vim.api.nvim_set_hl(0, "FloatBorder",           { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "TelescopeBorder",       { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "TelescopePromptBorder", { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "TelescopeResultsBorder",{ fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "CmpDocBorder",          { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "BlinkCmpDocBorder",     { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "BlinkCmpMenuBorder",    { fg = border_fg, bg = popup_bg })
  vim.api.nvim_set_hl(0, "NotifyBorder",          { fg = border_fg, bg = popup_bg })
end

local float_backdrop_filetypes = {
  lazy = true,
  mason = true,
  TelescopePrompt = true,
}

local function get_win_highlight(win)
  return vim.api.nvim_get_option_value("winhighlight", { win = win })
end

local function is_float_target(win)
  if not vim.api.nvim_win_is_valid(win) then return false end
  local config = vim.api.nvim_win_get_config(win)
  if config.relative == "" then return false end
  local buf = vim.api.nvim_win_get_buf(win)
  if float_backdrop_filetypes[vim.bo[buf].filetype] then return true end
  local winhighlight = get_win_highlight(win)
  return winhighlight:find("LazyNormal", 1, true) ~= nil
    or winhighlight:find("MasonNormal", 1, true) ~= nil
    or winhighlight:find("Telescope", 1, true) ~= nil
end

local backdrop_win = nil
local backdrop_buf = nil

local function close_backdrop()
  local w, b = backdrop_win, backdrop_buf
  backdrop_win, backdrop_buf = nil, nil
  if w and vim.api.nvim_win_is_valid(w) then pcall(vim.api.nvim_win_close, w, true) end
  if b and vim.api.nvim_buf_is_valid(b) then pcall(vim.api.nvim_buf_delete, b, { force = true }) end
end

local function open_backdrop(zindex)
  if backdrop_win and vim.api.nvim_win_is_valid(backdrop_win) then
    vim.api.nvim_win_set_config(backdrop_win, {
      relative = "editor", width = vim.o.columns, height = vim.o.lines,
      row = 0, col = 0, zindex = zindex,
    })
    return
  end
  backdrop_buf = vim.api.nvim_create_buf(false, true)
  backdrop_win = vim.api.nvim_open_win(backdrop_buf, false, {
    relative = "editor",
    width = vim.o.columns, height = vim.o.lines,
    row = 0, col = 0,
    style = "minimal", focusable = false,
    zindex = zindex, noautocmd = true,
  })
  vim.bo[backdrop_buf].bufhidden = "wipe"
  vim.bo[backdrop_buf].buftype = "nofile"
  vim.bo[backdrop_buf].filetype = "nv_float_backdrop"
  vim.wo[backdrop_win].winhighlight = "Normal:LazyBackdrop"
  vim.wo[backdrop_win].winblend = 60
end

local function refresh_backdrop()
  local zindex
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if is_float_target(win) then
      local tz = (vim.api.nvim_win_get_config(win).zindex or 50) - 1
      zindex = zindex and math.min(zindex, tz) or tz
    end
  end
  if not zindex then close_backdrop() else open_backdrop(math.max(1, zindex)) end
end

local function fix_tabline_colors()
  local c = current_palette()
  if not c then return end

  -- NvChad tabufline uses "Tb" prefix: TbFill, TbBufOn, TbBufOff, etc.
  vim.api.nvim_set_hl(0, "TbFill",              { bg = c.black2 })
  vim.api.nvim_set_hl(0, "TbBufOn",             { fg = c.white, bg = c.black })
  vim.api.nvim_set_hl(0, "TbBufOff",            { fg = c.light_grey, bg = c.black2 })
  vim.api.nvim_set_hl(0, "TbBufOnClose",        { fg = c.red, bg = c.black })
  vim.api.nvim_set_hl(0, "TbBufOffClose",       { fg = c.grey_fg, bg = c.black2 })
  vim.api.nvim_set_hl(0, "TbBufOnModified",     { fg = c.green, bg = c.black })
  vim.api.nvim_set_hl(0, "TbBufOffModified",    { fg = c.red, bg = c.black2 })
  vim.api.nvim_set_hl(0, "TbTabOn",             { fg = c.red, bg = c.black })
  vim.api.nvim_set_hl(0, "TbTabOff",            { fg = c.light_grey, bg = c.black2 })
  vim.api.nvim_set_hl(0, "TbTabNewBtn",         { fg = c.light_grey, bg = c.one_bg })
  vim.api.nvim_set_hl(0, "TbThemeToggleBtn",    { fg = c.light_grey, bg = c.one_bg2 })
  vim.api.nvim_set_hl(0, "TbCloseAllBufsBtn",   { fg = c.black, bg = c.red })
end

-- Write base46 integration highlights to cache file so lazy-loaded
-- plugins (tabufline, nvimtree, treesitter, etc.) pick up current theme colors.
local function regenerate_cache(name)
  local base46 = require("base46")
  local ok, highlights = pcall(base46.get_integration, name)
  if not ok then return end
  if not highlights then return end
  local cache = {}
  for hlname, hlopts in pairs(highlights) do
    local parts = {}
    for k, v in pairs(hlopts) do
      if type(v) == "string" then
        table.insert(parts, string.format("%s=%q", k, v))
      elseif type(v) == "boolean" then
        table.insert(parts, string.format("%s=%s", k, tostring(v)))
      else
        table.insert(parts, string.format("%s=%s", k, tostring(v)))
      end
    end
    table.insert(cache, string.format(
      "vim.api.nvim_set_hl(0,%q,{%s})", hlname, table.concat(parts, ",")))
  end
  local f = io.open(vim.g.base46_cache .. name, "w")
  if f then f:write(table.concat(cache, "\n")) f:close() end
end

local function regenerate_all_caches()
  local base46 = require("base46")
  for name, _ in pairs(base46.opts.integrations) do
    regenerate_cache(name)
  end
end

--- Load a theme by name. base46's bundled themes go through `base46.load`,
--- anything else (e.g. a user-supplied colors/<name>.lua) through `:colorscheme`.
---@return boolean success
local function apply_theme(name)
  local base46 = require("base46")
  if base46.get_builtin_theme(name) then
    base46.load(name)
    return true
  end
  return (pcall(vim.cmd.colorscheme, name))
end

--- Re-apply everything that derives from the palette after a theme change.
--- `base46.load` only sets `vim.g.colors_name`, it does not fire ColorScheme,
--- so these cannot rely on the autocmd below.
local function on_theme_applied()
  regenerate_all_caches()
  fix_tabline_colors()
  fix_popup_colors()
  refresh_backdrop()
end

local function load_theme()
  local base46 = require("base46")

  -- chadrc.lua is merged into nvconfig, so this picks up M.base46.theme,
  -- theme_toggle, transparency and hl_override from there.
  local nvcfg_ok, nvcfg = pcall(require, "nvconfig")
  if nvcfg_ok and nvcfg.base46 then
    base46.setup(nvcfg.base46)
  end

  local theme = base46.opts.theme or "onedark"
  if not apply_theme(theme) then
    vim.notify(
      "base46 theme '" .. theme .. "' not available, falling back to onedark",
      vim.log.levels.WARN,
      { title = "theme" }
    )
    theme = "onedark"
    apply_theme(theme)
  end
  base46.opts.theme = theme

  -- NvChad's tabufline expects base46.toggle_theme, which this base46 build
  -- does not ship. Toggle purely in memory so that no file in the config
  -- directory gets rewritten (the config is managed declaratively).
  base46.toggle_theme = function()
    local toggles = base46.opts.theme_toggle
    if type(toggles) ~= "table" or #toggles < 2 then
      vim.notify(
        "Set base46.theme_toggle in chadrc.lua to enable theme toggling",
        vim.log.levels.WARN,
        { title = "theme" }
      )
      return
    end
    local next_theme = (base46.current_theme == toggles[1]) and toggles[2] or toggles[1]
    if not apply_theme(next_theme) then
      vim.notify("base46 theme '" .. next_theme .. "' not available", vim.log.levels.ERROR, { title = "theme" })
      return
    end
    base46.opts.theme = next_theme
    on_theme_applied()
  end

  on_theme_applied()
end

-- Apply the configured theme once startup has settled
vim.schedule(load_theme)

vim.api.nvim_create_autocmd({ "FileType", "WinNew", "WinClosed", "WinEnter", "BufWinEnter", "BufWinLeave", "VimResized" }, {
  callback = function()
    refresh_backdrop()
  end,
})

-- Re-apply runtime overrides on any colorscheme change (e.g. theme toggle)
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "*",
  callback = function()
    vim.defer_fn(function()
      fix_tabline_colors()
      fix_popup_colors()
      refresh_backdrop()
    end, 100)
  end,
})
