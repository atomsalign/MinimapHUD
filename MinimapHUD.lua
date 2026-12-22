-- MinimapHUD: move the real minimap to the middle of the screen, large and
-- see-through, so the game's own tracking blips (herbs, ore) and anything
-- drawn on the minimap (pfQuest, pfQuest-Router) show up around your character.
-- WoW 1.12 / Lua 5.0. Toggle with /hud or a key binding.

BINDING_HEADER_MINIMAPHUD = "MinimapHUD"
BINDING_NAME_MINIMAPHUD_TOGGLE = "Toggle minimap HUD"

local DEFAULTS = {
  size = 720,      -- pixels across
  alpha = 0.55,    -- 0..1, whole minimap (terrain and blips together)
  zoom = 2,        -- 0 (far) .. 5 (close)
  x = 0, y = 0,    -- offset from screen centre
  round = true,    -- round by default, /hud shape for square
  tint = 0,        -- 0..0.8, dark layer to tone down the terrain (test it)
  version = 4,
}

local HUD = CreateFrame("Frame", "MinimapHUDFrame", UIParent)
local active = false
local saved = {}          -- original minimap state
local hidden = {}         -- minimap children we hid

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccMinimapHUD|r: " .. msg)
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

-- the square mask ships with the addon: a plain white texture with full
-- alpha, so nothing of the map gets cut away
local SQUARE_MASK = "Interface\\AddOns\\MinimapHUD\\SquareMask"
local function SetShape(round)
  if round then
    Minimap:SetMaskTexture("Textures\\MinimapMask")
  else
    Minimap:SetMaskTexture(SQUARE_MASK)
  end
end

-- optional dark layer over the map. Whether the game draws tracking blips
-- above or below it is up to the client, so it is off by default: try it.
local tint = CreateFrame("Frame", nil, Minimap)
tint:SetAllPoints(Minimap)
tint.tex = tint:CreateTexture(nil, "BACKGROUND")
tint.tex:SetAllPoints(tint)
tint.tex:SetTexture(0, 0, 0)
tint:Hide()

local function ApplyLayout()
  local db = DB()
  tint.tex:SetAlpha(db.tint or 0)
  if (db.tint or 0) > 0 then tint:Show() else tint:Hide() end
  Minimap:ClearAllPoints()
  Minimap:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
  Minimap:SetWidth(db.size)
  Minimap:SetHeight(db.size)
  Minimap:SetAlpha(db.alpha)
  Minimap:SetZoom(db.zoom)
  SetShape(db.round)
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
  ApplyLayout()
  active = true
  HUD.reapply = 2   -- frames: apply again after other addons react
end

local function Disable()
  if not active then return end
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
  SetShape(not (pfUI and pfUI.minimap))
  active = false
end

function MinimapHUD_Toggle()
  if active then Disable() else Enable() end
end

function MinimapHUD_IsActive()
  return active
end

HUD:SetScript("OnUpdate", function()
  if this.reapply then
    this.reapply = this.reapply - 1
    if this.reapply <= 0 then
      this.reapply = nil
      if active then ApplyLayout() end
    end
  end
end)

-- zoning can reset the zoom; keep the HUD as configured
HUD:RegisterEvent("VARIABLES_LOADED")
HUD:RegisterEvent("PLAYER_ENTERING_WORLD")
HUD:RegisterEvent("MINIMAP_UPDATE_ZOOM")
HUD:SetScript("OnEvent", function()
  if event == "VARIABLES_LOADED" then
    if type(MinimapHUD_DB) ~= "table" then MinimapHUD_DB = {} end
    -- version 4: 720 px and round by default (square stays one /hud shape away)
    if (MinimapHUD_DB.version or 1) < 4 then
      MinimapHUD_DB.size, MinimapHUD_DB.round, MinimapHUD_DB.version = 720, true, 4
    end
    for k, v in pairs(DEFAULTS) do
      if MinimapHUD_DB[k] == nil then MinimapHUD_DB[k] = v end
    end
  elseif active then
    ApplyLayout()
  end
end)

local function Help()
  local C, G = "|cff33ffcc", "|cff999999"
  local db = DB()
  Print("big see-through minimap in the middle of the screen")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud|r " .. G .. "- toggle the HUD (or set a key: Key Bindings > MinimapHUD)|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud size <px>|r " .. G .. "- size across (now " .. db.size .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud alpha <0-1>|r " .. G .. "- see-through amount (now " .. db.alpha .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud zoom <0-5>|r " .. G .. "- 0 = far, 5 = close (now " .. db.zoom .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud move <x> <y>|r " .. G .. "- offset from screen centre (now " .. db.x .. " " .. db.y .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud tint <0-0.8>|r " .. G .. "- darken the terrain, 0 = off (now " .. (db.tint or 0) .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud shape|r " .. G .. "- round or square (now " .. (db.round and "round" or "square") .. ")|r")
  DEFAULT_CHAT_FRAME:AddMessage(C .. "/hud reset|r " .. G .. "- back to default settings|r")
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
  elseif cmd == "size" and tonumber(a) then
    db.size = math.max(140, math.min(1200, tonumber(a)))
    Print("size " .. db.size)
  elseif cmd == "alpha" and tonumber(a) then
    db.alpha = math.max(0.05, math.min(1, tonumber(a)))
    Print("alpha " .. db.alpha)
  elseif cmd == "zoom" and tonumber(a) then
    db.zoom = math.max(0, math.min(5, math.floor(tonumber(a))))
    Print("zoom " .. db.zoom)
  elseif cmd == "move" and tonumber(a) and tonumber(b) then
    db.x, db.y = tonumber(a), tonumber(b)
    Print("offset " .. db.x .. " " .. db.y)
  elseif cmd == "tint" and tonumber(a) then
    db.tint = math.max(0, math.min(0.8, tonumber(a)))
    Print("tint " .. db.tint)
  elseif cmd == "shape" then
    db.round = not db.round
    Print("shape " .. (db.round and "round" or "square"))
  elseif cmd == "reset" then
    for k, v in pairs(DEFAULTS) do db[k] = v end
    Print("settings reset")
  else
    Help()
    return
  end
  if active then ApplyLayout() end
end
