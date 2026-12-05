-- NvChad extra configuration.
--
-- History: this file used to bootstrap the DankMaterialShell (DMS) matugen theme,
-- which required the `dms` binary on PATH and ~/.config/DankMaterialShell/settings.json.
-- That dependency is gone: the palette now comes from the base46 themes named in
-- chadrc.lua, and light or dark is chosen from the XDG desktop portal's
-- org.freedesktop.appearance setting, which every desktop that implements the
-- Settings portal reports.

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
-- base46 owns that serialisation (including `term` and `colors`, which the
-- integrations here never covered), so delegate instead of keeping a second
-- copy that has to track the highlight table format.
local function regenerate_all_caches()
  pcall(function()
    require("base46").compile()
  end)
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

--- Appearance the desktop asks applications to use, read from the XDG desktop
--- portal.
---
--- `org.freedesktop.appearance color-scheme` is the desktop-independent answer:
--- GNOME, KDE and anything else implementing org.freedesktop.portal.Settings
--- report it, so nothing here has to know which shell is running. 0 means no
--- preference, 1 dark, 2 light.
---@return "light"|"dark"|nil
local function portal_appearance()
  if vim.fn.executable("gdbus") ~= 1 then
    return nil
  end
  local out = vim.fn.system({
    "gdbus",
    "call",
    "--session",
    "--dest",
    "org.freedesktop.portal.Desktop",
    "--object-path",
    "/org/freedesktop/portal/desktop",
    "--method",
    "org.freedesktop.portal.Settings.Read",
    "org.freedesktop.appearance",
    "color-scheme",
  })
  if vim.v.shell_error ~= 0 then
    return nil
  end
  local value = tonumber(out:match("uint32 (%d+)"))
  return ({ [1] = "dark", [2] = "light" })[value]
end

--- Pick the theme from `theme_toggle` whose base46 type matches `mode`.
--- Matching by type rather than by position keeps chadrc free of any ordering
--- requirement.
---@param mode "light"|"dark"
---@return string|nil
local function theme_for_mode(mode)
  local base46 = require("base46")
  local toggles = base46.opts.theme_toggle
  if type(toggles) ~= "table" then
    return nil
  end
  for _, name in ipairs(toggles) do
    local builtin = base46.get_builtin_theme(name)
    if builtin and builtin.type == mode then
      return name
    end
  end
  return nil
end

--- Re-apply the palette after the desktop flipped appearance. A manual toggle
--- is overridden by the next signal, which is intended: the desktop owns this.
local function refresh_appearance()
  local mode = portal_appearance()
  local name = mode and theme_for_mode(mode)
  if not name then
    return
  end
  local base46 = require("base46")
  if base46.current_theme == name then
    return
  end
  if not apply_theme(name) then
    return
  end
  base46.opts.theme = name
  on_theme_applied()
end

local appearance_timer = vim.uv.new_timer()
local function schedule_appearance_refresh()
  appearance_timer:stop()
  appearance_timer:start(200, 0, vim.schedule_wrap(refresh_appearance))
end

--- Follow appearance changes without polling: the portal emits SettingChanged on
--- the same bus, and `gdbus monitor` prints every signal it sees.
local function watch_portal_appearance()
  if _G._portal_appearance_watch or vim.fn.executable("gdbus") ~= 1 then
    return
  end
  local job = vim.fn.jobstart({
    "gdbus",
    "monitor",
    "--session",
    "--dest",
    "org.freedesktop.portal.Desktop",
    "--object-path",
    "/org/freedesktop/portal/desktop",
  }, {
    on_stdout = function(_, data)
      for _, line in ipairs(data or {}) do
        if line:find("color%-scheme") then
          schedule_appearance_refresh()
          return
        end
      end
    end,
    on_exit = function()
      _G._portal_appearance_watch = nil
    end,
  })
  if job > 0 then
    _G._portal_appearance_watch = job
  end
end

--- Palette the desktop published for this editor, if any.
---
--- The desktop layer renders `desktop-palette.lua` into Neovim's state
--- directory; the only thing assumed here is its shape: a Lua table of hex
--- strings, of which `surface` is the one used so far.
---@return table|nil
local function desktop_palette()
  local path = vim.fn.stdpath("state") .. "/desktop-palette.lua"
  if vim.fn.filereadable(path) ~= 1 then
    return nil
  end
  local ok, palette = pcall(dofile, path)
  if not ok or type(palette) ~= "table" or type(palette.surface) ~= "string" then
    return nil
  end
  return palette
end

local function load_theme()
  local base46 = require("base46")

  -- chadrc.lua is merged into nvconfig, so this picks up M.base46.theme,
  -- theme_toggle, transparency and hl_override from there.
  local nvcfg_ok, nvcfg = pcall(require, "nvconfig")
  if nvcfg_ok and nvcfg.base46 then
    base46.setup(nvcfg.base46)
  end

  -- chadrc's `theme` is only the fallback for a desktop that reports nothing.
  local mode = portal_appearance()
  local theme = (mode and theme_for_mode(mode)) or base46.opts.theme or "onedark"
  -- Panels and every other "black" surface take the desktop's own panel
  -- colour; the syntax colours stay those of the bundled theme. The copy keeps
  -- the theme module pristine, so a reload after a palette change shifts from
  -- the original values instead of stacking on the previous ones. base46.load
  -- resolves named colours against theme_tables at load time, so this has to be
  -- in place before apply_theme runs.
  local palette = desktop_palette()
  local builtin = base46.get_builtin_theme(theme)
  if palette and builtin then
    local design = vim.deepcopy(builtin)
    base46.theme_set_bg(design, palette.surface)
    base46.theme_tables[theme] = design
  end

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
    local current = base46.get_builtin_theme(base46.current_theme or "")
    local want = (current and current.type == "dark") and "light" or "dark"
    local next_theme = theme_for_mode(want)
      or ((base46.current_theme == toggles[1]) and toggles[2] or toggles[1])
    if not apply_theme(next_theme) then
      vim.notify("base46 theme '" .. next_theme .. "' not available", vim.log.levels.ERROR, { title = "theme" })
      return
    end
    base46.opts.theme = next_theme
    on_theme_applied()
  end

  watch_portal_appearance()
  on_theme_applied()
end

-- The desktop layer re-renders the palette and signals running editors, so this
-- side needs no polling and no file watch for palette changes.
local palette_signal = vim.uv.new_signal()
palette_signal:start("sigusr1", vim.schedule_wrap(load_theme))

-- Without the monitor (no gdbus, or the job died) re-check on focus instead of
-- polling on a timer.
vim.api.nvim_create_autocmd("FocusGained", {
  callback = function()
    if not _G._portal_appearance_watch then
      schedule_appearance_refresh()
    end
  end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if _G._portal_appearance_watch then
      vim.fn.jobstop(_G._portal_appearance_watch)
      _G._portal_appearance_watch = nil
    end
    appearance_timer:stop()
    palette_signal:stop()
  end,
})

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
