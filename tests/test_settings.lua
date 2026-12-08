-- Task 7：設定頁（選項頁＋獨立視窗）。選項頁與視窗各建一份內容，共用 QuestMapGuideDB.font
local function gamefonts()
  local sizes = { Normal = 12, NormalSmall = 10, NormalLarge = 16, Highlight = 12, DisableSmall = 10 }
  for k, sz in pairs(sizes) do
    local g = CreateFont("GameFont" .. k)
    g:SetFont("Fonts\\FRIZQT__.TTF", sz, "")
    H.installed["GameFont" .. k] = true
  end
end
local function setup(opts)
  opts = opts or {}
  H.reset({ locale = opts.locale or "zhTW" })
  H.framesStartShown = opts.startShown   -- 真實用戶端：新建框架預設顯示
  _G.QuestMapGuideSettings = nil
  gamefonts()
  QMG_Data, QMG_Meta = nil, nil
  dofile(H.dir .. "/tools/fixtures/export_v2_small.lua")
  local wm = H.widget("Frame")
  wm.GetMapID = function() return 1429 end
  wm.OnMapChanged = function() end
  _G.WorldMapFrame = wm; H.installed.WorldMapFrame = true
  _G.C_Map = { GetMapInfo = function(id) return { mapID = id, mapType = 3, name = "地圖" .. id } end }; H.installed.C_Map = true
  _G.hooksecurefunc = function(t, name, fn) local old = t[name]; t[name] = function(...) if old then old(...) end fn(...) end end
  H.installed.hooksecurefunc = true
  _G.issecretvalue = function() return false end; H.installed.issecretvalue = true
  if opts.registerError then
    _G.Settings.RegisterCanvasLayoutCategory = function() error("Settings API unavailable") end
  end
  QuestMapGuideDB = opts.db
  local ns = H.load(H.tocFiles("QuestMapGuide_Forever.toc"))
  H.fire("ADDON_LOADED", "QuestMapGuide")
  return ns
end
local function pageContent()   -- 選項頁那一份內容
  local cat = H.settingsCategories[1]
  if not cat then return nil end
  cat.panel:Show()   -- 選項頁被打開（遊戲選到這一頁時父框架顯示）
  return cat.panel.content
end
local function selectEntry(dd, label)
  dd:GenerateMenu()
  for _, e in ipairs(dd._entries) do
    if e.label == label then e.select(); return true end
  end
  return false
end
local function selectedLabel(dd)
  dd:GenerateMenu()
  for _, e in ipairs(dd._entries) do if e.isSelected() then return e.label end end
end

-- locale_symmetric：zh 與 en 的 key 集合相同
do
  local keys = { "settingsTitle", "fontLabel", "sizeLabel", "previewTitle", "previewSub", "resetDefaults", "configHint" }
  local zh = setup({ locale = "zhTW" })
  local zhv = {}
  for _, k in ipairs(keys) do zhv[k] = zh.L(k); H.check(zhv[k] ~= k, "zh 有 " .. k) end
  local en = setup({ locale = "enUS" })
  for _, k in ipairs(keys) do
    H.check(en.L(k) ~= k, "en 有 " .. k)
    H.check(en.L(k) ~= zhv[k], "en 與 zh 不同 " .. k)
  end
  -- 直接比較兩張表的 key 集合（Locale 檔裡的 zhTW 與 enUS 區塊）
  local text = io.open(H.dir .. "/Locale.lua"):read("*a")
  local function keysOf(block)
    local s = {}
    for k in block:gmatch("\n  ([%w_]+) = ") do s[k] = true end
    return s
  end
  local zhBlock = text:match("local zhTW = {(.-)\n}\n")
  local enBlock = text:match("local enUS = {(.-)\n}\n")
  local a, b = keysOf(zhBlock), keysOf(enBlock)
  for k in pairs(a) do H.check(b[k], "enUS 缺 key：" .. k) end
  for k in pairs(b) do H.check(a[k], "zhTW 缺 key：" .. k) end
end

-- 不用 ⚙ ▼ ✓（遊戲字型缺字會變方框）：去掉註解後不准出現
do
  local text = io.open(H.dir .. "/Settings.lua"):read("*a")
  local code = text:gsub("%-%-[^\n]*", "")
  for _, ch in ipairs({ "⚙", "▼", "✓" }) do H.check(not code:find(ch, 1, true), "Settings.lua 不准出現 " .. ch) end
end

-- two_copies_share_db
do
  local ns = setup()
  local page = pageContent()
  H.check(page ~= nil, "選項頁已註冊並建好內容")
  H.check(H.settingsCategories[1].registered, "RegisterAddOnCategory 有呼叫")
  H.check(ns.Settings.category ~= nil, "Settings.category 有值")
  H.check(selectEntry(page.dropdown, ns.L("fontHei")), "選項頁下拉有黑體")
  H.eq(QuestMapGuideDB.font.face, "hei", "選項頁改字型 → 存檔變更")
  ns.Settings.open()
  local win = _G.QuestMapGuideSettings
  H.check(win ~= nil and win:IsShown(), "視窗開啟")
  H.eq(selectedLabel(win.content.dropdown), ns.L("fontHei"), "視窗下拉顯示同一值")
  -- 視窗改字級 → 選項頁滑桿跟著
  win.content.slider._scripts.OnValueChanged(win.content.slider, 1.2)
  H.eq(QuestMapGuideDB.font.scale, 1.2, "視窗改字級 → 存檔")
  H.eq(page.slider:GetValue(), 1.2, "選項頁滑桿同步")
  H.eq(page.valueText:GetText(), "120%", "選項頁標籤同步")
  -- 沒顯示的那份不即時重畫，OnShow 補上
  H.eq(selectedLabel(win.content.dropdown), ns.L("fontHei"), "視窗下拉選中的是存檔的字型")
  win:Hide()
  QuestMapGuideDB.font.face = "kai"; ns.Font.set(nil, 1.0)
  H.eq(win.content.valueText:GetText(), "120%", "隱藏中的視窗不重畫")
  win:Show()
  H.eq(win.content.valueText:GetText(), "100%", "再顯示時 OnShow 補上")
  H.eq(selectedLabel(win.content.dropdown), ns.L("fontKai"), "OnShow 後下拉同步")
end

-- slash_config_opens_window
do
  local ns = setup()
  H.check(_G.QuestMapGuideSettings == nil, "沒開過就沒有視窗")
  SlashCmdList.QUESTMAPGUIDE("config")
  local win = _G.QuestMapGuideSettings
  H.check(win ~= nil and win:IsShown(), "/qmg config 開視窗")
  local found = false
  for _, n in ipairs(UISpecialFrames) do if n == "QuestMapGuideSettings" then found = true end end
  H.check(found, "視窗在 UISpecialFrames（Esc 關閉）")
  H.eq(#H.settingsCategories, 1, "/qmg config 不另外註冊")
end

-- settings_register_failure_isolated
do
  local ns = setup({ registerError = true })
  H.check(ns.Settings.category == nil, "註冊失敗 → category 為 nil")
  H.check(ns.Panel and ns.Panel.frame ~= nil, "Panel 照常建立")
  SlashCmdList.QUESTMAPGUIDE("config")
  H.check(_G.QuestMapGuideSettings ~= nil and _G.QuestMapGuideSettings:IsShown(), "註冊失敗後 /qmg config 仍可開")
end

-- slider_steps
do
  local ns = setup()
  local c = pageContent()
  local calls = 0
  local origSet = ns.Font.set
  ns.Font.set = function(...) calls = calls + 1; return origSet(...) end
  c.slider._scripts.OnValueChanged(c.slider, 1.27)
  H.eq(QuestMapGuideDB.font.scale, 1.3, "1.27 → 存檔 1.3")
  H.eq(c.valueText:GetText(), "130%", "標籤 130%")
  H.eq(calls, 1, "第一次變更呼叫 Font.set 一次")
  c.slider._scripts.OnValueChanged(c.slider, 1.3)
  H.eq(calls, 1, "值未變不再呼叫 Font.set")
  -- refresh 的程式設值不寫回：從別處改存檔，滑桿跟著動但不再呼叫 Font.set
  origSet(nil, 1.1)
  H.eq(c.slider:GetValue(), 1.1, "滑桿跟著存檔")
  H.eq(c.valueText:GetText(), "110%", "標籤跟著存檔")
  H.eq(calls, 1, "程式設值不觸發 Font.set")
end

-- reset_defaults
do
  local ns = setup({ db = { font = { face = "hei", scale = 1.2 } } })
  local c = pageContent()
  c.reset._scripts.OnClick(c.reset)
  H.eq(QuestMapGuideDB.font.face, "game", "恢復預設：face game")
  H.eq(QuestMapGuideDB.font.scale, 1.0, "恢復預設：scale 1.0")
  H.eq(c.valueText:GetText(), "100%", "標籤回 100%")
  H.eq(selectedLabel(c.dropdown), ns.L("fontGame"), "下拉回跟隨遊戲")
end

-- failed_message
do
  local ns = setup()
  local c = pageContent()
  H.check(not c.message._shown, "平常不顯示訊息")
  -- 字型檔在探測之後才消失：Font.set 失敗
  ns.Font.available()
  H.missingFonts[ "Fonts\\bKAI00M.TTF" ] = true
  H.check(selectEntry(c.dropdown, ns.L("fontKai")), "選楷體")
  H.eq(c.message:GetText(), ns.L("fontFailed"), "失敗訊息文字")
  H.check(c.message._shown, "失敗訊息顯示")
  H.eq(QuestMapGuideDB.font.face, "game", "失敗後存檔回 game")
  H.eq(selectedLabel(c.dropdown), ns.L("fontGame"), "下拉回跟隨遊戲")
  H.check(c.message._tc ~= nil and c.message._tc[1] > c.message._tc[3], "訊息是紅褐警示色")
  H.missingFonts = {}
  H.check(selectEntry(c.dropdown, ns.L("fontHei")), "改選黑體")
  H.check(not c.message._shown, "成功後訊息隱藏")
end

-- single_option_disabled
do
  local ns = setup()
  ns.Font.available = function() return {} end
  local c = pageContent()
  c.refresh()
  H.check(c.dropdown.Disable == nil and c.dropdown.SetEnabled == nil, "假下拉沒有未取證的停用方法（manifest 不列）")
  H.eq(c.message:GetText(), ns.L("fontNoChinese"), "顯示沒有中文字型說明")
  H.check(c.message._shown, "說明顯示")
  c.dropdown:GenerateMenu()
  H.eq(#c.dropdown._entries, 1, "只有一個選項")
end

-- preview_has_parchment_bg
do
  local ns = setup()
  local p = pageContent().preview
  H.check(p.under ~= nil and p.under._ct ~= nil, "預覽有 SetColorTexture 的底")
  local u = ns.Theme.UNDER
  H.check(p.under._ct[1] == u[1] and p.under._ct[2] == u[2] and p.under._ct[3] == u[3], "底色是 Theme.UNDER")
  H.check(p.box.top._ct ~= nil and p.box.left._ct ~= nil, "有 1px 邊框")
  H.eq(p.title:GetText(), ns.L("previewTitle"), "預覽標題")
  H.eq(p.sub:GetText(), ns.L("previewSub"), "預覽副標")
end

-- 有停用方法時才停用：真實客戶端有 SetEnabled 時要被呼叫
do
  local ns = setup()
  local c = pageContent()
  local last
  c.dropdown.SetEnabled = function(_, on) last = on end
  ns.Font.available = function() return {} end
  c.refresh()
  H.eq(last, false, "有 SetEnabled 時單一選項 → 停用")
  ns.Font.available = function() return { "kai" } end
  c.refresh()
  H.eq(last, true, "有可選字型 → 啟用")
end

-- window_reentry：視窗建到一半失敗，下次不會再建同名框架、UISpecialFrames 不重複
do
  local ns = setup()
  local realCF = _G.CreateFrame
  local failOnce = true
  _G.CreateFrame = function(kind, name, parent, tpl)
    if failOnce and parent == _G.QuestMapGuideSettings and name == nil then failOnce = false; error("boom") end
    return realCF(kind, name, parent, tpl)
  end
  H.check(not pcall(ns.Settings.open), "第一次開視窗失敗")
  _G.CreateFrame = realCF
  H.check(pcall(ns.Settings.open), "第二次開成功")
  local named, special = 0, 0
  for _, f in ipairs(H.frames) do if f._name == "QuestMapGuideSettings" then named = named + 1 end end
  for _, n in ipairs(UISpecialFrames) do if n == "QuestMapGuideSettings" then special = special + 1 end end
  H.eq(named, 1, "只有一個同名框架")
  H.eq(special, 1, "UISpecialFrames 只登記一次")
  H.check(_G.QuestMapGuideSettings:IsShown() and _G.QuestMapGuideSettings.content ~= nil, "視窗顯示且內容補建")
end

-- config_ignores_options_page_visibility：選項頁第一次打開前沒有父框架，IsVisible 回 true（BFT 實測）
do
  local ns = setup()
  local page = H.settingsCategories[1].panel
  page._shown = true   -- 沒有父框架且 IsVisible() == true，但從沒走過 OnShow
  H.eq(page:IsVisible(), true, "前提：選項頁 IsVisible 為 true")
  SlashCmdList.QUESTMAPGUIDE("config")
  H.check(_G.QuestMapGuideSettings ~= nil and _G.QuestMapGuideSettings:IsShown(), "/qmg config 照樣開視窗")
end

-- show_propagation：中間有隱藏層時，更下層的 OnShow 不觸發
do
  H.reset()
  local top = CreateFrame("Frame", nil, UIParent)
  local mid = CreateFrame("Frame", nil, top)
  local leaf = CreateFrame("Frame", nil, mid)
  mid._shown, leaf._shown = false, true
  local fired = 0
  leaf._scripts.OnShow = function() fired = fired + 1 end
  top:Show()
  H.eq(fired, 0, "中間層隱藏 → 葉子不收 OnShow")
  mid:Show()
  H.eq(fired, 1, "中間層顯示 → 葉子收到 OnShow")
end

-- first_open_refreshes：真實用戶端新建的框架預設是顯示的（沒父框架時 IsVisible 也是 true）。
-- 選項頁若沒先藏起來，第一次打開不是「隱藏→顯示」、OnShow 不觸發；存檔的值要在打開後（甚至打開前）就對
do
  local ns = setup({ startShown = true, db = { font = { face = "kai", scale = 1.2 } } })
  local cat = H.settingsCategories[1]
  H.check(cat ~= nil, "選項頁已註冊")
  local page = cat.panel
  H.eq(page:IsShown(), false, "註冊後選項頁是隱藏的（第一次打開才是真的隱藏→顯示）")
  local c = page.content
  H.eq(c.valueText:GetText(), "120%", "建立時標籤就是存檔值（不等 OnShow）")
  H.eq(c.slider:GetValue(), 1.2, "建立時滑桿就是存檔值")
  page:Show()   -- 遊戲選到這一頁
  H.eq(selectedLabel(c.dropdown), ns.L("fontKai"), "打開後下拉是存檔的字型")
  H.eq(c.slider:GetValue(), 1.2, "打開後滑桿是存檔字級")
  H.eq(c.valueText:GetText(), "120%", "打開後標籤是存檔字級")
  -- 打開後 OnShow 有觸發：改設定時這份會即時重畫
  ns.Font.set("hei", 1.0)
  H.eq(c.valueText:GetText(), "100%", "打開後的設定變更會即時重畫這一份")
end
