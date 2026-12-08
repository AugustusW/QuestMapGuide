-- 字型物件：面板與明細的文字都用這裡建的 5 個字型物件，字型與字級由帳號存檔 QuestMapGuideDB.font 決定。
-- 預設（face="game"、scale=1.0）只做 SetFontObject(GameFontX)，不呼叫 SetFont：
-- 與 0.4.2 直接用 GameFontX 樣板逐像素相同，而且遊戲字型被其他插件換掉時會即時跟著變。
local ADDON, ns = ...

local Font = {}
ns.Font = Font

Font.KINDS = { "Normal", "NormalSmall", "NormalLarge", "Highlight", "DisableSmall" }
-- 路徑與大小寫照遊戲內實測（BigFontTuner）：副檔名是大寫 .TTF
Font.FACES = {
  { key = "kai",   path = "Fonts\\bKAI00M.TTF", label = "fontKai" },
  { key = "hei",   path = "Fonts\\bHEI00M.TTF", label = "fontHei" },
  { key = "heib",  path = "Fonts\\bHEI01B.TTF", label = "fontHeiBold" },
  { key = "lei",   path = "Fonts\\bLEI00D.TTF", label = "fontLei" },
  { key = "arkai", path = "Fonts\\ARKai_T.TTF",  label = "fontArKai" },
}

local SCALE_MIN, SCALE_MAX, ROW_BASE = 0.8, 1.3, 36
local objs = {}        -- kind -> Font 物件（第一次用到才建立）
local custom = {}      -- kind -> true：這個物件 SetFont 過（之後 SetFontObject 蓋不掉自己設的值，切回預設要抄回來）
local listeners = {}
local availCache
local lastSig          -- 上次 apply 的有效結果簽章，沒變就不通知

local function round(x) return math.floor(x + 0.5) end

local function facePath(key)
  for _, f in ipairs(Font.FACES) do if f.key == key then return f.path end end
end

local function gameObj(kind) return _G["GameFont" .. kind] end

-- 建立（或取得）字型物件；剛建好先繼承遊戲字型，預設就不用再套一次
function Font.obj(kind)
  local o = objs[kind]
  if o then return o end
  o = CreateFont("QuestMapGuideFont" .. kind)
  objs[kind] = o
  local g = gameObj(kind)
  if g then o:SetFontObject(g) end
  return o
end

-- 不走字型物件繼承的元件（搜尋框）：orig 是元件建立時 GetFont 讀到的 {path, size, flags}。
-- 不能拿 EditBox:GetFontObject() 當來源再 SetFontObject 回去：遊戲回的是 EditBox 自己的匿名字型物件，
-- 繞成繼承迴圈會讓用戶端堆疊溢位崩潰（0.5.0 測試版 1，Panel.lua:760）。
-- 預設（game＋1.0）還原 orig；其他照設定直接 SetFont。成功回 true；失敗退回 orig 的字型、字級照設定。
function Font.applyTo(widget, orig)
  if not (widget and orig and orig[1]) then return true end
  local face, scale = Font.get()
  local size = type(orig[2]) == "number" and orig[2] or 12
  if face == "game" and scale == 1.0 then
    -- 沒改過就完全不碰（同 0.4.2）；改過才還原
    if orig.changed then
      pcall(widget.SetFont, widget, orig[1], size, orig[3] or "")
      orig.changed = nil
    end
    return true
  end
  orig.changed = true
  local sOk, ret = pcall(widget.SetFont, widget, facePath(face) or orig[1], round(size * scale), orig[3] or "")
  if sOk and ret ~= false then return true end
  pcall(widget.SetFont, widget, orig[1], round(size * scale), orig[3] or "")
  return false
end

-- 建 FontString 並指定 QMG 字型物件（取代原本的 "GameFontX" 樣板；預設兩者渲染相同）
function Font.fontString(parent, kind)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFontObject(Font.obj(kind))
  return fs
end

-- 讀存檔並夾範圍：scale 非數字 1.0、夾 0.8–1.3、四捨五入到 0.1；未知 face 當 "game"
function Font.get()
  local db = type(QuestMapGuideDB) == "table" and QuestMapGuideDB.font
  local face, scale = "game", 1.0
  if type(db) == "table" then
    if db.face == "game" or facePath(db.face) then face = db.face end
    if type(db.scale) == "number" and db.scale == db.scale then
      scale = math.floor(db.scale * 10 + 0.5) / 10
      if scale < SCALE_MIN then scale = SCALE_MIN elseif scale > SCALE_MAX then scale = SCALE_MAX end
    end
  end
  return face, scale
end

function Font.rowH()
  local _, scale = Font.get()
  return math.floor(ROW_BASE * scale + 0.5)
end

-- 載入後第一次問才驗證（pcall SetFont 在探測用的字型物件上），結果快取
function Font.available()
  if availCache then return availCache end
  -- 永恆用戶端的 CreateFont 一定要帶名稱（不帶會丟錯）；同名重建前先取現成的
  local list, probe = {}, _G.QuestMapGuideFontProbe or CreateFont("QuestMapGuideFontProbe")
  for _, f in ipairs(Font.FACES) do
    local pOk, ret = pcall(probe.SetFont, probe, f.path, 12, "")
    if pOk and ret ~= false then list[#list + 1] = f.key end
  end
  availCache = list
  return list
end

local function eachKind(fn)
  for _, kind in ipairs(Font.KINDS) do fn(kind) end
end

local function inherit()
  eachKind(function(kind)
    local g = gameObj(kind)
    if not g then return end
    local o = Font.obj(kind)
    -- 永恆實機（0.5.0 測試版 3）：SetFont 過的物件只 SetFontObject 不會恢復，要把遊戲字型目前的值抄回來。
    -- 沒改過的物件照舊只繼承（遊戲字型被別的插件換掉時即時跟著變）；改過的物件在每次 apply 重抄，
    -- 大地圖每次開啟都會 apply，簽章含 GameFontX 的 GetFont，遊戲字型變了也會跟上
    if custom[kind] then o:CopyFontObject(g) end
    o:SetFontObject(g)
  end)
end

-- 單一 kind 套用非預設的字型與字級；成功回 true（有些用戶端失敗是回傳 false 不是丟錯）
function Font.applyKind(kind, face, scale)
  local g, o = gameObj(kind), Font.obj(kind)
  if not g then return true end
  local path = facePath(face)
  local gp, gs, gf = g:GetFont()
  custom[kind] = true
  o:CopyFontObject(g)   -- 保留顏色、陰影
  if type(gs) ~= "number" then gs = 12 end
  local sOk, ret = pcall(o.SetFont, o, path or gp, round(gs * scale), gf or "")
  return sOk and ret ~= false
end

-- 有效結果的簽章：存檔的字型與字級，加上各來源字型物件目前的 GetFont（別的插件換了遊戲字型也算變）
local function signature(face, scale)
  local parts = { face, tostring(scale) }
  eachKind(function(kind)
    local g = gameObj(kind)
    if g then
      local p, sz, fl = g:GetFont()
      parts[#parts + 1] = tostring(p) .. "|" .. tostring(sz) .. "|" .. tostring(fl)
    end
  end)
  return table.concat(parts, ";")
end

-- 套用目前存檔。回傳 ok, failedFace；失敗時字型物件退回遊戲字型、存檔 face 改回 "game"（scale 保留）。
-- 有效結果與上次相同（而且沒失敗）就不通知監聽者：大地圖每次開啟都會呼叫，不該讓明細重建
function Font.apply()
  local face, scale = Font.get()
  local ok, failed = true, nil
  if face == "game" and scale == 1.0 then
    inherit()
  else
    local function run(useFace)
      local good = true
      eachKind(function(kind)
        if good and not Font.applyKind(kind, useFace, scale) then good = false end
      end)
      return good
    end
    local pOk, rOk = pcall(run, face)
    if not (pOk and rOk) then
      ok, failed = false, face
      if type(QuestMapGuideDB) == "table" and type(QuestMapGuideDB.font) == "table" then QuestMapGuideDB.font.face = "game" end
      inherit()
      if scale ~= 1.0 then pcall(run, "game") end   -- 字級照存檔，字型用遊戲目前的路徑
    end
  end
  local sig = signature(select(1, Font.get()), select(2, Font.get()))
  if ok and sig == lastSig then return ok, failed end
  lastSig = ok and sig or nil
  for _, fn in ipairs(listeners) do pcall(fn, ok, failed) end
  return ok, failed
end

-- 寫存檔後套用；nil 代表不改。未知 face 不寫入、回 false
function Font.set(face, scale)
  if type(QuestMapGuideDB) ~= "table" then return false end
  local db = QuestMapGuideDB.font
  if type(db) ~= "table" then db = { face = "game", scale = 1.0 }; QuestMapGuideDB.font = db end
  if face ~= nil then
    if face ~= "game" and not facePath(face) then return false end
    db.face = face
  end
  if scale ~= nil then
    if type(scale) ~= "number" then return false end
    db.scale = math.max(SCALE_MIN, math.min(SCALE_MAX, math.floor(scale * 10 + 0.5) / 10))   -- 與 get 同一套夾範圍
  end
  return Font.apply()
end

function Font.onChange(fn) listeners[#listeners + 1] = fn end

ns.Core.on("PLAYER_LOGIN", function() Font.apply() end)
