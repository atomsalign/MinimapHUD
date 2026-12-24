-- MinimapHUD: move the real minimap to the middle of the screen, large and
-- see-through, with a ring and compass directions around your character.
-- The game's own tracking blips (herbs, ore) and anything drawn on the
-- minimap (pfQuest, pfQuest-Router) show up on it.
-- WoW 1.12.1 / Lua 5.0. Toggle with /hud or a key binding.

if MinimapHUD_Classic then setfenv(1, MinimapHUD_Classic) end   -- newer clients, see Classic.lua

BINDING_HEADER_MINIMAPHUD = "MinimapHUD"
BINDING_NAME_MINIMAPHUD_TOGGLE = "Toggle minimap HUD"

local DEFAULTS = {
  size = 720,         -- pixels across
  alpha = 0.55,       -- 0..1, minimap opacity with terrain shown
  nodeAlpha = 0.9,    -- 0..1, minimap opacity with terrain hidden
  zoom = 2,           -- 0 (far) .. 5 (close)
  x = 0, y = 0,       -- offset from screen centre
  terrain = false,    -- false hides the map and keeps the dots
  ring = true,        -- ring and compass directions
  tint = 0,           -- 0..0.8, dark layer over the terrain
  round = true,       -- always round; kept for pfQuest-Router
  hover = "alt",      -- hold this key to hover dots for their names: alt, shift, ctrl or off
  version = 6,
}

local ADDON = "Interface\\AddOns\\MinimapHUD\\"
local FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local ROUND_MASK = "Textures\\MinimapMask"
local NO_TERRAIN_MASK = ADDON .. "NoTerrain"
local SQUARE_MASK = "Interface\\Buttons\\WHITE8X8"   -- pfUI's square minimap

local HUD = CreateFrame("Frame", "MinimapHUDFrame", UIParent)
local active = false
local hovering = false
local saved = {}          -- original minimap state
local hidden = {}         -- minimap children we hid

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cffff7d0aMinimap|r|cffbbbbbbHUD|r: " .. msg)
end

local function DB()
  return MinimapHUD_DB
end

-- children of the minimap that should stay visible on the HUD:
-- pfQuest pins and overlays (names start with "pf") and route drawings
local function KeepChild(frame)
  local name = frame:GetName()
  if not name then
    -- unnamed children are usually drawing layers (pfQuest-Router etc.)
    return true
  end
  return string.find(name, "^pf") ~= nil
    or string.find(name, "^GatherMatePin") ~= nil or string.find(name, "^Questie") ~= nil
end

local function HideClutter()
  local kids = { Minimap:GetChildren() }
  for i = 1, table.getn(kids) do
    local f = kids[i]
    if f:IsShown() and not KeepChild(f) then
      f:Hide()
      table.insert(hidden, f)
    end
  end
end

local function RestoreClutter()
  for i = 1, table.getn(hidden) do
    hidden[i]:Show()
  end
  hidden = {}
end

-- optional dark layer over the map
local tint = CreateFrame("Frame", nil, Minimap)
tint:SetAllPoints(Minimap)
tint.tex = tint:CreateTexture(nil, "BACKGROUND")
tint.tex:SetAllPoints(tint)
if tint.tex.SetColorTexture then
  tint.tex:SetColorTexture(0, 0, 0)
else
  tint.tex:SetTexture(0, 0, 0)
end
tint:Hide()

-- ring and compass directions ------------------------------------

local overlay = CreateFrame("Frame", "MinimapHUDOverlay", UIParent)
overlay:SetFrameStrata("BACKGROUND")
overlay:Hide()

local ring = overlay:CreateTexture(nil, "OVERLAY")
ring:SetTexture(ADDON .. "Ring")
ring:SetBlendMode("ADD")
ring:SetVertexColor(0, 1, 0, 0.75)
ring:SetPoint("CENTER", overlay, "CENTER", 0, 0)

-- clockwise from north, which is up unless the minimap rotates
local DIRECTIONS = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local letters = {}
for i = 1, table.getn(DIRECTIONS) do
  local fs = overlay:CreateFontString(nil, "OVERLAY")
  fs:SetFont(FONT, 15, "OUTLINE")
  fs:SetTextColor(1, 0.82, 0, 0.85)
  fs:SetText(DIRECTIONS[i])
  fs.angle = (i - 1) * math.pi / 4
  letters[i] = fs
end

-- turn: how far the map has rotated, in radians (always 0 on 1.12.1)
local function PlaceLetters(turn)
  local r = DB().size * 0.445
  for i = 1, table.getn(letters) do
    local fs = letters[i]
    local angle = fs.angle + turn
    fs:ClearAllPoints()
    fs:SetPoint("CENTER", overlay, "CENTER", math.sin(angle) * r, math.cos(angle) * r)
  end
end

local function LayoutOverlay()
  local db = DB()
  local size = db.size
  overlay:ClearAllPoints()
  overlay:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
  overlay:SetWidth(size)
  overlay:SetHeight(size)
  overlay:SetFrameLevel(Minimap:GetFrameLevel() + 10)
  ring:SetWidth(size * 0.98)
  ring:SetHeight(size * 0.98)
  PlaceLetters(0)
  if db.ring then overlay:Show() else overlay:Hide() end
end

-- layout ---------------------------------------------------------------------------

local applying
local function ApplyLayout()
  if applying then return end   -- SetZoom can fire MINIMAP_UPDATE_ZOOM
  applying = true
  local db = DB()
  tint.tex:SetAlpha(db.tint or 0)
  if db.terrain and (db.tint or 0) > 0 then tint:Show() else tint:Hide() end
  Minimap:ClearAllPoints()
  Minimap:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
  Minimap:SetWidth(db.size)
  Minimap:SetHeight(db.size)
  Minimap:SetAlpha(db.terrain and db.alpha or db.nodeAlpha)
  Minimap:SetZoom(db.zoom)
  Minimap:SetMaskTexture(db.terrain and ROUND_MASK or NO_TERRAIN_MASK)
  LayoutOverlay()
  applying = nil
end

local function Enable()
  if active then return end
  -- remember everything we are about to change
  saved.parent = Minimap:GetParent()
  saved.points = {}
  for i = 1, Minimap:GetNumPoints() do
    local p, rel, rp, x, y = Minimap:GetPoint(i)
    saved.points[i] = { p, rel, rp, x, y }
  end
  saved.width, saved.height = Minimap:GetWidth(), Minimap:GetHeight()
  saved.scale = Minimap:GetScale()
  saved.alpha = Minimap:GetAlpha()
  saved.strata = Minimap:GetFrameStrata()
  saved.level = Minimap:GetFrameLevel()
  saved.zoom = Minimap:GetZoom()
  saved.mouse = Minimap:IsMouseEnabled()
  saved.wheel = Minimap:IsMouseWheelEnabled()

  Minimap:SetParent(UIParent)
  Minimap:SetScale(1)
  Minimap:SetFrameStrata("BACKGROUND")
  -- click-through, so it never blocks targeting or camera turning
  Minimap:EnableMouse(false)
  Minimap:EnableMouseWheel(false)
  HideClutter()
  active = true
  ApplyLayout()
  HUD.reapply = 2   -- frames: apply again after other addons react
end

local function Disable()
  if not active then return end
  hovering = false
  overlay:Hide()
  tint:Hide()
  RestoreClutter()
  Minimap:SetParent(saved.parent or MinimapCluster)
  Minimap:ClearAllPoints()
  for i = 1, table.getn(saved.points) do
    local s = saved.points[i]
    Minimap:SetPoint(s[1], s[2], s[3], s[4], s[5])
  end
  Minimap:SetWidth(saved.width)
  Minimap:SetHeight(saved.height)
  Minimap:SetScale(saved.scale)
  Minimap:SetAlpha(saved.alpha)
  Minimap:SetFrameStrata(saved.strata)
  Minimap:SetFrameLevel(saved.level)
  Minimap:SetZoom(saved.zoom)
  Minimap:EnableMouse(saved.mouse)
  Minimap:EnableMouseWheel(saved.wheel)
  -- pfUI uses a square minimap, the default UI a round one
  Minimap:SetMaskTexture((pfUI and pfUI.minimap) and SQUARE_MASK or ROUND_MASK)
  active = false
end

function MinimapHUD_Toggle()
  if active then Disable() else Enable() end
end

function MinimapHUD_IsActive()
  return active
end

local HOVER_KEYS = { alt = IsAltKeyDown, shift = IsShiftKeyDown, ctrl = IsControlKeyDown }

-- the game shows tooltips for its own dots only while the minimap takes the
-- mouse; take it only while the hover key is held, so clicks pass through
local function UpdateHover()
  local key = HOVER_KEYS[DB().hover]
  local want = active and key and key() and true or false
  if want ~= hovering then
    hovering = want
    Minimap:EnableMouse(want)
    if not want and GameTooltip:IsOwned(Minimap) then GameTooltip:Hide() end
  end
end

HUD:SetScript("OnUpdate", function()
  if active then UpdateHover() end
  if this.reapply then
    this.reapply = this.reapply - 1
    if this.reapply <= 0 then
      this.reapply = nil
      if active then ApplyLayout() end
    end
  end
end)

-- newer clients have a rotating minimap option: turn the directions along
if CLASSIC_CLIENT then
  local last
  overlay:SetScript("OnUpdate", function()
    local turn = GetCVar("rotateMinimap") == "1" and GetPlayerFacing() or 0
    if turn ~= last then
      last = turn
      PlaceLetters(turn)
    end
  end)
  overlay:SetScript("OnShow", function() last = nil end)
end

-- zoning can reset the zoom; keep the HUD as configured
HUD:RegisterEvent("VARIABLES_LOADED")
HUD:RegisterEvent("PLAYER_ENTERING_WORLD")
HUD:RegisterEvent("MINIMAP_UPDATE_ZOOM")
HUD:SetScript("OnEvent", function()
  if event == "VARIABLES_LOADED" then
    if type(MinimapHUD_DB) ~= "table" then MinimapHUD_DB = {} end
    local db = MinimapHUD_DB
    if (db.version or 1) < 4 then db.size = 720 end
    -- version 5: the square shape is gone, ring and directions added
    if (db.version or 1) < 5 then db.round, db.version = true, 5 end
    -- version 6: the map hidden by default, only the dots show
    if db.version < 6 then db.terrain, db.version = false, 6 end
    for k, v in pairs(DEFAULTS) do
      if db[k] == nil then db[k] = v end
    end
  elseif active then
    ApplyLayout()
  end
end)

local function Help()
  local C, G = "|cffff7d0a", "|cff999999"
  local db = DB()
  Print("big see-through minimap in the middle of the screen")
  local function H(cmd, text) DEFAULT_CHAT_FRAME:AddMessage(C .. cmd .. "|r " .. G .. "- " .. text .. "|r") end
  H("/hud", "toggle the HUD (or set a key: Key Bindings > MinimapHUD)")
  H("/hud terrain", "show or hide the map, the dots stay (now " .. (db.terrain and "shown" or "hidden") .. ")")
  H("/hud hover <alt|shift|ctrl|off>", "hold this key to see the names of herb and ore dots (now " .. db.hover .. ")")
  H("/hud ring", "ring and directions on or off (now " .. (db.ring and "on" or "off") .. ")")
  H("/hud size <px>", "size across (now " .. db.size .. ")")
  H("/hud alpha <0-1>", "opacity with the map shown (now " .. db.alpha .. ")")
  H("/hud nodealpha <0-1>", "opacity with the map hidden (now " .. db.nodeAlpha .. ")")
  H("/hud zoom <0-5>", "0 = far, 5 = close (now " .. db.zoom .. ")")
  H("/hud move <x> <y>", "offset from screen centre (now " .. db.x .. " " .. db.y .. ")")
  H("/hud tint <0-0.8>", "darken the map, 0 = off (now " .. (db.tint or 0) .. ")")
  H("/hud reset", "back to default settings")
end

SLASH_MINIMAPHUD1 = "/hud"
SLASH_MINIMAPHUD2 = "/minimaphud"
SlashCmdList["MINIMAPHUD"] = function(msg)
  msg = string.lower(msg or "")
  local _, _, cmd, a, b = string.find(msg, "^(%S*)%s*(%S*)%s*(%S*)")
  local db = DB()

  if cmd == "" then
    MinimapHUD_Toggle()
    return
  elseif cmd == "help" then
    Help()
    return
  elseif cmd == "terrain" then
    db.terrain = not db.terrain
    Print("map " .. (db.terrain and "shown" or "hidden"))
  elseif cmd == "hover" and (HOVER_KEYS[a] or a == "off") then
    db.hover = a
    Print(a == "off" and "hover key off" or ("hold " .. a .. " to see dot names"))
  elseif cmd == "ring" then
    db.ring = not db.ring
    Print("ring and directions " .. (db.ring and "on" or "off"))
  elseif cmd == "size" and tonumber(a) then
    db.size = math.max(140, math.min(1200, tonumber(a)))
    Print("size " .. db.size)
  elseif cmd == "alpha" and tonumber(a) then
    db.alpha = math.max(0.05, math.min(1, tonumber(a)))
    Print("alpha " .. db.alpha)
  elseif cmd == "nodealpha" and tonumber(a) then
    db.nodeAlpha = math.max(0.05, math.min(1, tonumber(a)))
    Print("node alpha " .. db.nodeAlpha)
  elseif cmd == "zoom" and tonumber(a) then
    db.zoom = math.max(0, math.min(5, math.floor(tonumber(a))))
    Print("zoom " .. db.zoom)
  elseif cmd == "move" and tonumber(a) and tonumber(b) then
    db.x, db.y = tonumber(a), tonumber(b)
    Print("offset " .. db.x .. " " .. db.y)
  elseif cmd == "tint" and tonumber(a) then
    db.tint = math.max(0, math.min(0.8, tonumber(a)))
    Print("tint " .. db.tint)
  elseif cmd == "reset" then
    for k, v in pairs(DEFAULTS) do db[k] = v end
    Print("settings reset")
  else
    Help()
    return
  end
  if active then ApplyLayout() end
end
