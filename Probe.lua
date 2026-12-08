-- /qmg probe：在永恆客戶端確認插件會用到的 API、widget 方法、template 是否存在。
-- 結果寫進 db.manifest（tools/gen_manifest.py 讀這裡），並記錄當下地圖 ID 與地圖類型。
local _, ns = ...

local Probe = {}
ns.Probe = Probe

Probe.APIS = {
  "C_QuestLog.IsQuestFlaggedCompleted", "C_QuestLog.GetAllCompletedQuestIDs", "C_QuestLog.IsOnQuest", "C_QuestLog.GetLogIndexForQuestID", "GetQuestsCompleted", "GetNumQuestLogEntries", "GetQuestLogTitle",
  "C_QuestLog.GetInfo", "C_QuestLog.GetNumQuestLogEntries", "GetQuestDifficultyColor", "UnitFactionGroup",
  "UnitRace", "UnitClass", "UnitLevel", "GetProfessions", "GetProfessionInfo", "WorldMapFrame",
  "WorldMapFrame.GetMapID", "WorldMapFrame.OnMapChanged", "WorldMapFrame.AddDataProvider", "WorldMapFrame.RemoveDataProvider",
  "MapCanvasDataProviderMixin", "MapCanvasPinMixin", "CreateFromMixins", "C_Map.GetMapInfo", "GetItemInfo",
  "C_Item.GetItemInfo", "debugprofilestop", "collectgarbage", "GetLocale", "GetBuildInfo", "InCombatLockdown",
  "hooksecurefunc", "C_Timer.After", "CreateFrame", "WorldMapFrame.GetCanvas", "GameTooltip", "GameTooltip.SetOwner",
  "GameTooltip.AddLine", "GameTooltip.Show", "GameTooltip.Hide", "GameFontNormal", "GameFontNormalLarge",
  "GameFontHighlight", "GameFontDisableSmall", "MapCanvasDataProviderMixin.OnMapChanged",
  "MapCanvasDataProviderMixin.RefreshAllData", "UnitGUID", "UnitName", "issecretvalue",
  "GetCoinTextureString", "WorldMapFrame.SetMapID",
  -- V298 副本：人在副本裡的判斷與副本代號、任務目標進度
  "IsInInstance", "GetInstanceInfo", "C_QuestLog.GetQuestObjectives",
  -- 0.0.3：明細（獎勵物品、經驗值、描述代入）用到的 API
  "GetQuestLogRewardXP", "C_QuestLog.SetSelectedQuest", "C_QuestLog.GetSelectedQuest", "UnitSex",
  "C_Item.GetItemIconByID", "C_Item.GetItemQualityByID", "C_Item.GetItemQualityColor", "ITEM_QUALITY_COLORS",
  "GameTooltip.SetItemByID", "C_CreatureInfo.GetClassInfo", "C_CreatureInfo.GetRaceInfo",
  -- 0.2.0：遊戲任務日誌點任務 → 面板切換（LogSelect.lua 掛 post-hook 的對象）
  "QuestMapFrame_ShowQuestDetails", "QuestLog_SetSelection", "SelectQuestLogEntry", "QuestMapFrame", "QuestLogFrame",
  -- 0.2.0：獎勵物品修飾鍵點擊（Detail.ModifiedItemClick）
  "HandleModifiedItemClick", "ChatEdit_InsertLink", "DressUpItemLink", "IsShiftKeyDown", "IsControlKeyDown",
  "C_Item.RequestLoadItemDataByID",
  -- 0.3.0：遊戲紀錄（Observe.lua，任務說明／交任務視窗）
  "GetQuestID", "GetTitleText", "GetObjectiveText", "GetRewardXP", "GetRewardMoney", "GetNumQuestRewards",
  "GetNumQuestChoices", "GetQuestItemLink", "GetQuestItemInfo", "C_Map.GetBestMapForUnit", "C_Map.GetPlayerMapPosition",
  -- 2026-11-27：任務日誌獎勵（日誌裡的任務資料缺物品獎勵時從日誌補）
  "GetNumQuestLogChoices", "GetNumQuestLogRewards", "GetQuestLogItemLink", "GetQuestLogChoiceInfo",
  "GetQuestLogRewardInfo", "GetQuestLogSelection",
  -- 2026-11-28：任務 Shift 點擊貼聊天
  "GetQuestLink", "C_QuestLog.GetQuestLink", "ChatFrame_OpenChat", "ToggleWorldMap",   -- GetQuestLogSelection：永恆 1.60 沒有（2026-11-27 探測）
  -- 2026-12-08：字型與設定頁（BigFontTuner 已在同客戶端實測；這裡讓本插件的探測存檔自己也有證據）
  "CreateFont", "Settings.RegisterCanvasLayoutCategory", "Settings.RegisterAddOnCategory",
}
Probe.TEMPLATES = {
  "BasicFrameTemplateWithInset", "UIPanelButtonTemplate", "UICheckButtonTemplate", "UIPanelScrollFrameTemplate",
  "WowStyle1DropdownTemplate", "InputBoxTemplate",
  "MinimalSliderWithSteppersTemplate", "OptionsSliderTemplate",   -- 設定頁滑桿（BFT：Slider 沒有 SetObeyStepDrag）
}
-- 樣板要用它的框架類型建：用 "Frame" 建滑桿／按鈕樣板，樣板 OnLoad 會呼叫 IsEnabled 等方法而報錯（永恆實機 2026-12-08）
Probe.TEMPLATE_TYPE = {
  UIPanelButtonTemplate = "Button", UICheckButtonTemplate = "CheckButton", UIPanelScrollFrameTemplate = "ScrollFrame",
  WowStyle1DropdownTemplate = "DropdownButton", InputBoxTemplate = "EditBox", OptionsSliderTemplate = "Slider",
}
Probe.WIDGETS = { "Frame", "Button", "EditBox", "ScrollFrame", "CheckButton" }

local function resolve(path)
  local cur = _G
  for part in path:gmatch("[^%.]+") do
    if type(cur) ~= "table" then return nil end
    local ok, v = pcall(function() return cur[part] end)
    if not ok then return nil end
    cur = v
  end
  return cur
end
Probe.resolve = resolve

function Probe.manifest()
  local m = { methods = {}, templates = {}, globals = {}, apis = {} }
  for _, kind in ipairs(Probe.WIDGETS) do
    local ok, f = pcall(CreateFrame, kind)
    local list = {}
    if ok and f then
      if f.SetAutoFocus then f:SetAutoFocus(false) end
      if f.ClearFocus then f:ClearFocus() end
      if f.Hide then f:Hide() end
      local mt = getmetatable(f)
      local idx = mt and mt.__index
      if type(idx) == "table" then
        for k, v in pairs(idx) do if type(v) == "function" then list[#list + 1] = k end end
        table.sort(list)
      end
    end
    m.methods[kind] = list
  end
  for _, t in ipairs(Probe.TEMPLATES) do
    local ok, f = pcall(CreateFrame, Probe.TEMPLATE_TYPE[t] or "Frame", nil, nil, t)
    if ok and f then   -- 沒有父框架的新框架預設顯示；EditBox 預設會搶鍵盤焦點（聊天框會打不了字）
      if f.SetAutoFocus then pcall(f.SetAutoFocus, f, false) end
      if f.ClearFocus then pcall(f.ClearFocus, f) end
      if f.Hide then pcall(f.Hide, f) end
    end
    m.templates[t] = ok and true or false
  end
  for _, name in ipairs(Probe.APIS) do
    local ok, v = pcall(resolve, name)
    local has = ok and v ~= nil
    m.globals[name] = has
    m.apis[name] = has  -- 完整路徑的存在與否（globals 同內容；gen_manifest 只取第一段）
  end
  m.build = select(2, GetBuildInfo())
  return m
end

-- 當下地圖：驗證「地圖類型 3 ＝ 區域」
function Probe.mapInfo()
  local id, mapType
  local wm = _G.WorldMapFrame
  if type(wm) == "table" and wm.GetMapID then
    local ok, v = pcall(wm.GetMapID, wm)
    if ok then id = v end
  end
  if id and C_Map and C_Map.GetMapInfo then
    local ok, info = pcall(C_Map.GetMapInfo, id)
    if ok and type(info) == "table" then mapType = info.mapType end
  end
  return id, mapType
end

-- 單位探測：永恆客戶端有「保密值」，碰到保密字串（比較、索引、串接）會報錯。
-- 只有 issecretvalue 確認為 false 才動值；沒有 issecretvalue 時一切包 pcall 並標記。
local function isSecret(v)
  if type(issecretvalue) ~= "function" then return nil end
  local ok, r = pcall(issecretvalue, v)
  if not ok then return nil end
  return r and true or false
end

function Probe.unit(unit)
  if type(UnitGUID) ~= "function" then return "none" end
  local okG, guid = pcall(UnitGUID, unit)
  local okN, name = pcall(UnitName, unit)
  if not okG or type(guid) == "nil" then return "none" end
  local r = {}
  local gs = isSecret(guid)
  r.guidSecret = gs
  if gs == false then
    local ok, prefix, npc = pcall(function()
      return type(guid) == "string" and guid:match("^([^%-]+)") or nil,
        type(guid) == "string" and guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-") or nil
    end)
    if ok then r.guidPrefix, r.npcId = prefix, tonumber(npc) end
    local okS, shape = pcall(function()
      if type(guid) ~= "string" then return nil end
      local head = guid:match("^[^%-]*") or ""
      local rest = guid:sub(#head + 1):gsub("%d", "N"):gsub("%x", "H")
      return head .. rest
    end)
    if okS then r.guidShape = shape end
  elseif gs == nil then
    r.guidTypeOnly = type(guid)
  end
  if okN then
    local ns_ = isSecret(name)
    r.nameSecret = ns_
    if ns_ == false and type(name) == "string" then r.nameLen = #name end
  end
  return r
end

function Probe.questInfo()
  local qlog = _G.C_QuestLog
  if type(qlog) ~= "table" or type(qlog.GetInfo) ~= "function" then return "none" end
  local n = 40
  if type(qlog.GetNumQuestLogEntries) == "function" then
    local okN, num = pcall(qlog.GetNumQuestLogEntries)
    if okN and type(num) == "number" then n = num end
  end
  for i = 1, n do
    local ok, info = pcall(qlog.GetInfo, i)
    if ok and type(info) == "table" and not (type(info.isHeader) == "boolean" and info.isHeader) then
      local keys = {}
      for k in pairs(info) do keys[#keys + 1] = tostring(k) end
      table.sort(keys)
      return table.concat(keys, ",")
    end
  end
  return "empty"
end

function Probe.difficultyType()
  if type(GetQuestDifficultyColor) ~= "function" then return "nil" end
  local ok, v = pcall(GetQuestDifficultyColor, 10)
  if not ok then return "error" end
  return type(v)
end

-- GetMoneyString(12345) 的回傳型別（常數引數，回傳只記型別）
function Probe.moneyStringType()
  if type(GetMoneyString) ~= "function" then return "nil" end
  local ok, v = pcall(GetMoneyString, 12345)
  if not ok then return "error" end
  return type(v)
end

-- 日誌中第一個任務的 questId（略過標題列）；沒有則回 nil
local function firstLogQuestId()
  local ql = _G.C_QuestLog
  if type(ql) ~= "table" or type(ql.GetInfo) ~= "function" then return nil end
  local n = 40
  if type(ql.GetNumQuestLogEntries) == "function" then
    local okN, num = pcall(ql.GetNumQuestLogEntries)
    if okN and type(num) == "number" then
      if ns.Core.secret(num) then return nil end   -- 保密的數量：當作沒有任務
      n = num
    end
  end
  for i = 1, n do
    local ok, info = pcall(ql.GetInfo, i)
    if ok and type(info) == "table" and not (type(info.isHeader) == "boolean" and info.isHeader)
        and type(info.questID) == "number" and not ns.Core.secret(info.questID) then
      return info.questID
    end
  end
  return nil
end

-- GetQuestLogRewardXP(日誌中某任務 questId)：只記結果型別（number 代表接受 questId 參數）。
-- none＝函式不存在、noQuest＝日誌沒有任務可測、error＝呼叫出錯；值本身不記。
function Probe.rewardXPType()
  if type(GetQuestLogRewardXP) ~= "function" then return "none" end
  local id = firstLogQuestId()
  if not id then return "noQuest" end
  local ok, v = pcall(GetQuestLogRewardXP, id)
  if not ok then return "error" end
  return type(v)
end

-- 任務日誌獎勵：對日誌裡每個任務（最多 25 個）用 C_QuestLog.SetSelectedQuest(questId) 選取
-- （永恆 1.60 沒有 SelectQuestLogEntry／GetQuestLogSelection，2026-11-27 探測存檔），讀可選／固定獎勵的物品 ID 與數量，
-- 取完還原原選取。回 none＝函式不存在、combat＝戰鬥中不讀；否則回 { {q, nc, nr, c={id}, r={id}, cn={數量}, rn={數量}, err?} }。
-- 保密值一律不碰（ns.Core.secret）；連結字串確認非保密才解析
local function itemIdOf(link)
  if type(link) ~= "string" or ns.Core.secret(link) then return nil end
  return tonumber(link:match("item:(%d+)"))
end

local function safeNum(v)
  if type(v) ~= "number" or ns.Core.secret(v) then return nil end
  return v
end

function Probe.logRewards()
  for _, f in ipairs({ "GetNumQuestLogChoices", "GetNumQuestLogRewards", "GetQuestLogItemLink" }) do
    if type(_G[f]) ~= "function" then return "none" end
  end
  local ql = _G.C_QuestLog
  if type(ql) ~= "table" or type(ql.GetInfo) ~= "function" or type(ql.SetSelectedQuest) ~= "function"
      or type(ql.GetSelectedQuest) ~= "function" then return "none" end
  if type(InCombatLockdown) == "function" and InCombatLockdown() then return "combat" end
  local n = 40
  if type(ql.GetNumQuestLogEntries) == "function" then
    local okN, num = pcall(ql.GetNumQuestLogEntries)
    if okN and safeNum(num) then n = num else return {} end
  end
  local okS, orig = pcall(ql.GetSelectedQuest)
  local out = {}
  for i = 1, n do
    if #out >= 25 then break end
    local ok, info = pcall(ql.GetInfo, i)
    if ok and type(info) == "table" and info.isHeader ~= true and safeNum(info.questID) then
      local rec = { q = info.questID }
      local okRun, err = pcall(function()
        ql.SetSelectedQuest(info.questID)
        rec.nc = safeNum(GetNumQuestLogChoices(info.questID))
        rec.nr = safeNum(GetNumQuestLogRewards(info.questID))
        for kind, key in pairs({ choice = "c", reward = "r" }) do
          local cnt = (kind == "choice") and rec.nc or rec.nr
          local ids, nums = {}, {}
          local infoFn = (kind == "choice") and _G.GetQuestLogChoiceInfo or _G.GetQuestLogRewardInfo
          for j = 1, math.min(cnt or 0, 10) do
            ids[#ids + 1] = itemIdOf(GetQuestLogItemLink(kind, j)) or 0
            if type(infoFn) == "function" then
              local _, _, num = infoFn(j, info.questID)
              nums[#nums + 1] = safeNum(num) or 0
            end
          end
          rec[key], rec[key .. "n"] = ids, nums
        end
      end)
      if not okRun then rec.err = type(err) == "string" and err:sub(1, 120) or "error" end
      out[#out + 1] = rec
    end
  end
  if okS and safeNum(orig) then pcall(ql.SetSelectedQuest, orig) end
  return out
end

-- 遊戲內建字型物件的 GetFont（路徑、大小、旗標）：決定「字型」設定的預設值與回退。
-- 每個各包 pcall；物件不存在或沒有 GetFont 記 "none"，呼叫出錯記 { err = 訊息 }
Probe.FONT_OBJECTS = { "GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontHighlight",
  "GameFontDisableSmall" }
function Probe.fonts()
  local out = {}
  for _, name in ipairs(Probe.FONT_OBJECTS) do
    local obj = _G[name]
    if type(obj) ~= "table" or type(obj.GetFont) ~= "function" then
      out[name] = "none"
    else
      local ok, path, size, flags = pcall(obj.GetFont, obj)
      if ok then
        out[name] = { path = path, size = size, flags = flags }
      else
        out[name] = { err = type(path) == "string" and path:sub(1, 120) or "error" }
      end
    end
  end
  return out
end

ns.Core.slash.probe = function()
  local db = ns.Core.db()
  db.manifest = Probe.manifest()
  db.probe = db.probe or {}
  db.probe.build = table.concat({ GetBuildInfo() }, " ")
  db.probe.unit = {
    issecretvalueExists = type(issecretvalue) == "function",
    mouseover = Probe.unit("mouseover"),
    target = Probe.unit("target"),
    questInfoKeys = Probe.questInfo(),
    difficultyColorType = Probe.difficultyType(),
  }
  local id, mapType = Probe.mapInfo()
  db.probe.mapId, db.probe.mapType = id, mapType
  db.probe.moneyStringType = Probe.moneyStringType()
  db.probe.rewardXPType = Probe.rewardXPType()
  db.probe.logRewards = Probe.logRewards()
  db.probe.fonts = Probe.fonts()
  print("|cffc9a24a" .. ns.L("panelTitle") .. "|r " ..
    string.format(ns.L("probeDone"), db.probe.build, tostring(id), tostring(mapType)))
end
