-- 設定頁：字型與字級。同一份內容建兩份（選項→插件頁、/qmg config 的獨立視窗），共用 QuestMapGuideDB.font。
-- 做法照 BigFontTuner Settings.lua 在永恆客戶端的實測：Settings.OpenToCategory 不會跳頁，所以 /qmg config 只開視窗；
-- Slider 沒有 SetObeyStepDrag；BackdropTemplate 的 SetBackdropColor 無效，預覽底色用 Texture。
-- 本檔不用 ⚙ ▼ ✓ 等字元（遊戲字型缺字會變方框），下拉箭頭由樣板自帶。
local ADDON, ns = ...
local L, Theme, Font = ns.L, ns.Theme, ns.Font

local S = {}
ns.Settings = S

local instances = {}   -- 每份內容的狀態，變更時一起重新整理
local win

local function pct(scale) return ("%d%%"):format(math.floor(scale * 100 + 0.5)) end
local function snap(v) return math.floor(v * 10 + 0.5) / 10 end

local function setColor(fs, c) fs:SetTextColor(c[1], c[2], c[3]) end

-- 失敗訊息／沒有中文字型說明共用下拉下方那一行：失敗（警示色）優先，其次單一選項的說明，否則隱藏。
-- 沒顯示的那份不重畫（Font.available 第一次呼叫才探測字型，不在載入時做）；它在 OnShow 時用 force 補上。
-- 「有沒有顯示」自己用 OnShow／OnHide 記，不問 IsVisible：選項頁第一次打開前沒有父框架，IsVisible 會回 true（BFT 2026-11-10 實測）
-- 下拉的啟用／停用沒有實測證據（BFT 只用 SetupMenu／GenerateMenu），有哪個方法才用哪個、包 pcall；
-- 都沒有就只靠下方說明文字與「只剩跟隨遊戲」的選單
local function setEnabled(dd, on)
  if dd.SetEnabled then pcall(dd.SetEnabled, dd, on)
  elseif on and dd.Enable then pcall(dd.Enable, dd)
  elseif not on and dd.Disable then pcall(dd.Disable, dd) end
end

local function refresh(inst, force)
  if not force and not inst.shown then return end
  local face, scale = Font.get()
  local avail = Font.available()
  inst.dropdown:GenerateMenu()
  setEnabled(inst.dropdown, #avail > 0)
  inst.slider.silent = true
  inst.slider:SetValue(scale)
  inst.slider.silent = false
  inst.valueText:SetText(pct(scale))
  local text, color
  if inst.failed then text, color = L("fontFailed"), Theme.WARN
  elseif #avail == 0 then text, color = L("fontNoChinese"), Theme.WARN end
  if text then
    inst.message:SetText(text)
    setColor(inst.message, color)
    inst.message:Show(); inst.messageBg:Show()
  else
    inst.message:Hide(); inst.messageBg:Hide()
  end
end

-- 設定變更（任何一份、或登入時套用失敗）後所有份數一起更新
Font.onChange(function(ok)
  for _, inst in ipairs(instances) do
    if ok ~= nil then inst.failed = (ok == false) end
    refresh(inst)
  end
end)

local function entries()
  local list = { { key = "game", label = L("fontGame") } }
  local avail = {}
  for _, k in ipairs(Font.available()) do avail[k] = true end
  for _, f in ipairs(Font.FACES) do
    if avail[f.key] then list[#list + 1] = { key = f.key, label = L(f.label) } end
  end
  return list
end

function S.build(parent)
  local c = CreateFrame("Frame", nil, parent)
  c:SetAllPoints()
  parent.content = c
  local inst = { failed = false, content = c }
  instances[#instances + 1] = inst
  c.refresh = function() refresh(inst, true) end

  local title = c:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", c, "TOPLEFT", 16, -16)
  title:SetText(L("panelTitle"))

  -- 字型
  local fontLabel = c:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  fontLabel:SetPoint("TOPLEFT", c, "TOPLEFT", 16, -56)
  fontLabel:SetText(L("fontLabel"))
  local dd = CreateFrame("DropdownButton", nil, c, "WowStyle1DropdownTemplate")
  dd:SetWidth(220)
  dd:SetPoint("TOPLEFT", c, "TOPLEFT", 90, -50)
  dd:SetupMenu(function(_, root)
    for _, e in ipairs(entries()) do
      root:CreateRadio(e.label, function() return (Font.get()) == e.key end, function()
        local ok = Font.set(e.key, nil)
        inst.failed = (ok == false)   -- 畫面由 Font.onChange 重畫
      end)
    end
  end)
  inst.dropdown, c.dropdown = dd, dd

  -- 下拉下方的一行訊息。設定畫布是深色的，警示色是為羊皮紙底挑的，所以訊息底下墊同色羊皮紙底
  local msgBg = c:CreateTexture(nil, "BACKGROUND")
  msgBg:SetColorTexture(Theme.UNDER[1], Theme.UNDER[2], Theme.UNDER[3], Theme.UNDER[4])
  local msg = c:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  msg:SetPoint("TOPLEFT", c, "TOPLEFT", 94, -80)
  msg:SetWidth(300)
  msg:SetJustifyH("LEFT")
  msg:SetWordWrap(true)
  msgBg:SetPoint("TOPLEFT", msg, "TOPLEFT", -4, 3)
  msgBg:SetPoint("BOTTOMRIGHT", msg, "BOTTOMRIGHT", 4, -3)
  msg:Hide(); msgBg:Hide()
  inst.message, c.message, inst.messageBg = msg, msg, msgBg

  -- 字級
  local sizeLabel = c:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  sizeLabel:SetPoint("TOPLEFT", c, "TOPLEFT", 16, -118)
  sizeLabel:SetText(L("sizeLabel"))
  local s = CreateFrame("Slider", nil, c, "BackdropTemplate")
  s:SetOrientation("HORIZONTAL")
  s:SetSize(180, 16)
  s:SetPoint("TOPLEFT", c, "TOPLEFT", 96, -118)
  s:SetBackdrop({
    bgFile = "Interface\\Buttons\\UI-SliderBar-Background",
    edgeFile = "Interface\\Buttons\\UI-SliderBar-Border",
    tile = true, tileSize = 8, edgeSize = 8,
    insets = { left = 3, right = 3, top = 6, bottom = 6 },
  })
  s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
  s:GetThumbTexture():SetSize(32, 32)
  s:SetMinMaxValues(0.8, 1.3)
  s:SetValueStep(0.1)
  -- 永恆客戶端的 Slider 沒有 SetObeyStepDrag（BFT 2026-11-07 實測 nil），間隔在 OnValueChanged 取
  if s.SetObeyStepDrag then s:SetObeyStepDrag(true) end
  local valueText = c:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  valueText:SetPoint("TOPLEFT", c, "TOPLEFT", 288, -118)
  s:SetScript("OnValueChanged", function(self, v)
    local snapped = snap(v)
    valueText:SetText(pct(snapped))
    if self.silent then return end          -- refresh 的程式設值不寫回存檔
    local _, cur = Font.get()
    if snapped == cur then return end        -- 值沒變（例：拖動中仍在同一格）不重套
    local ok = Font.set(nil, snapped)
    inst.failed = (ok == false)
  end)
  inst.slider, c.slider, inst.valueText, c.valueText = s, s, valueText, valueText
  -- 建立時就放上存檔的值：第一次顯示前不靠 OnShow 也不會看到滑桿在最左、標籤空白（silent：不寫回存檔、不探測字型）
  do
    local _, scale0 = Font.get()
    s.silent = true
    s:SetValue(scale0)
    s.silent = false
    valueText:SetText(pct(scale0))
  end

  -- 預覽：羊皮紙底（與面板同底）＋1px 邊框，字用 QMG 自己的字型物件，所以看到的就是實際套用的結果
  local pv = CreateFrame("Frame", nil, c)
  pv:SetSize(360, 72)
  pv:SetPoint("TOPLEFT", c, "TOPLEFT", 16, -154)
  local under = Theme.paint(pv)
  local box = Theme.box(pv)
  Theme.boxColor(box, { 0, 0, 0, 0 }, Theme.HEAD)
  local pt = Font.fontString(pv, "NormalLarge")
  pt:SetPoint("TOPLEFT", pv, "TOPLEFT", 10, -10)
  pt:SetText(L("previewTitle"))
  setColor(pt, Theme.HEAD)
  local ps = Font.fontString(pv, "Normal")
  ps:SetPoint("TOPLEFT", pv, "TOPLEFT", 10, -42)
  ps:SetText(L("previewSub"))
  setColor(ps, Theme.MUTED)
  pv.under, pv.box, pv.title, pv.sub = under, box, pt, ps
  c.preview = pv

  -- 恢復預設：只重設字型與字級
  local reset = CreateFrame("Button", nil, c, "UIPanelButtonTemplate")
  reset:SetSize(110, 24)
  reset:SetPoint("TOPLEFT", c, "TOPLEFT", 266, -238)
  reset:SetText(L("resetDefaults"))
  reset:SetScript("OnClick", function()
    local ok = Font.set("game", 1.0)
    inst.failed = (ok == false)
  end)
  c.reset = reset

  c:Show()   -- 建立時就是顯示狀態（遊戲預設如此），父框架顯示時才會觸發 OnShow
  c:HookScript("OnShow", function() inst.shown = true; refresh(inst, true) end)
  c:HookScript("OnHide", function() inst.shown = false end)
  return c
end

local function ensureWindow()
  if not win then
    local f = CreateFrame("Frame", "QuestMapGuideSettings", UIParent, "BasicFrameTemplateWithInset")
    win = f   -- 先記下來：後面失敗時下次不會再建第二個同名框架、也不會重複登記 UISpecialFrames
    f:SetSize(400, 300)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Hide()
    if f.TitleText then f.TitleText:SetText(L("panelTitle") .. " " .. L("settingsTitle")) end
    tinsert(UISpecialFrames, "QuestMapGuideSettings")   -- Esc 關閉
  end
  if not win.content then   -- 內容上次沒建成就重建
    local panel = CreateFrame("Frame", nil, win)
    panel:Show()   -- 遊戲裡子框架預設就是顯示的
    panel:SetPoint("TOPLEFT", win, "TOPLEFT", 4, -24)
    panel:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -4, 4)
    win.content = S.build(panel)
  end
  return win
end

function S.open()
  ensureWindow():Show()
end

-- 選項→插件頁：整段包 pcall，任何失敗都不影響其他功能；成功才設 S.category
ns.Core.on("ADDON_LOADED", function(name)
  if name ~= ADDON then return end
  pcall(function()
    local page = CreateFrame("Frame")
    S.build(page)
    page:Hide()   -- 遊戲裡沒父框架的新框架預設是顯示的；不先藏起來，第一次打開就不是「隱藏→顯示」，OnShow 不會觸發
    local cat = _G.Settings.RegisterCanvasLayoutCategory(page, L("panelTitle"))
    _G.Settings.RegisterAddOnCategory(cat)
    S.category = cat
  end)
end)
