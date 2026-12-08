-- Task 6：QMG 自己的字型物件（Font.lua）與面板接線
local function gamefonts()
  local sizes = { Normal = 12, NormalSmall = 10, NormalLarge = 16, Highlight = 12, DisableSmall = 10 }
  for k, sz in pairs(sizes) do
    local g = CreateFont("GameFont" .. k)
    g:SetFont("Fonts\\FRIZQT__.TTF", sz, "")
    H.installed["GameFont" .. k] = true
  end
end
local function setup(db)
  H.reset({ locale = "zhTW" })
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
  QuestMapGuideDB = db
  local ns = H.load(H.tocFiles("QuestMapGuide_Forever.toc"))
  H.fire("ADDON_LOADED", "QuestMapGuide")
  return ns
end
local function path(o) return (o:GetFont()) end
local function size(o) return select(2, o:GetFont()) end

-- game_default_inherits：預設不呼叫 SetFont，物件繼承 GameFontX
do
  local ns = setup()
  local calls = 0
  for _, k in ipairs(ns.Font.KINDS) do
    local o = ns.Font.obj(k)
    local orig = o.SetFont
    o.SetFont = function(...) calls = calls + 1; return orig(...) end
  end
  H.eq(ns.Font.apply(), true, "預設 apply 成功")
  for _, k in ipairs(ns.Font.KINDS) do
    H.eq(ns.Font.obj(k)._inherit, _G["GameFont" .. k], "預設 " .. k .. " 繼承 GameFont" .. k)
  end
  H.eq(calls, 0, "預設不呼叫 SetFont")
  H.eq(QuestMapGuideDB.font.face, "game", "Core 寫入字型預設 face")
  H.eq(QuestMapGuideDB.font.scale, 1.0, "Core 寫入字型預設 scale")
end

-- game_follows_game_font_change：不需重套
do
  local ns = setup()
  ns.Font.apply()
  GameFontNormal:SetFont("Fonts\\bKAI00M.TTF", 14, "")
  H.eq(path(ns.Font.obj("Normal")), "Fonts\\bKAI00M.TTF", "跟隨遊戲字型變更")
  H.eq(size(ns.Font.obj("Normal")), 14, "跟隨遊戲字級變更")
end

-- face_and_scale_size
do
  local ns = setup()
  H.eq(ns.Font.set("hei", 1.2), true, "set hei 1.2")
  H.eq(path(ns.Font.obj("Normal")), "Fonts\\bHEI00M.TTF", "hei 路徑")
  H.eq(size(ns.Font.obj("Normal")), 14, "12*1.2 四捨五入 14")
  H.eq(size(ns.Font.obj("NormalLarge")), 19, "16*1.2=19.2 -> 19")
  H.eq(QuestMapGuideDB.font.face, "hei", "存進帳號 DB")
  H.eq(ns.Font.set("nope", nil), false, "未知 face 拒絕")
  H.eq(QuestMapGuideDB.font.face, "hei", "拒絕後存檔不變")
end

-- game_with_scale_uses_game_path
do
  local ns = setup()
  GameFontNormal:SetFont("Fonts\\bKAI00M.TTF", 12, "OUTLINE")
  ns.Font.set("game", 1.3)
  H.eq(path(ns.Font.obj("Normal")), "Fonts\\bKAI00M.TTF", "game+scale 用遊戲目前路徑")
  H.eq(size(ns.Font.obj("Normal")), 16, "floor(12*1.3+0.5)=16")
  H.eq(select(3, ns.Font.obj("Normal"):GetFont()), "OUTLINE", "flags 保留")
end

-- missing_font_falls_back
do
  local ns = setup({ font = { face = "hei", scale = 1.0 } })
  H.missingFonts["Fonts\\bHEI00M.TTF"] = true
  local ok, failed = ns.Font.apply()
  H.eq(ok, false, "缺檔 apply 回 false")
  H.eq(failed, "hei", "回報失敗字型")
  H.eq(QuestMapGuideDB.font.face, "game", "存檔改回 game")
  H.eq(ns.Font.obj("Normal")._inherit, GameFontNormal, "物件退回繼承")
  H.eq(path(ns.Font.obj("Normal")), "Fonts\\FRIZQT__.TTF", "退回後是遊戲字型")
  -- 失敗後還有 scale：字級照存檔、字型用遊戲路徑
  QuestMapGuideDB.font = { face = "hei", scale = 1.3 }
  ok, failed = ns.Font.apply()
  H.eq(ok, false, "scale 1.3 缺檔也回 false")
  H.eq(path(ns.Font.obj("Normal")), "Fonts\\FRIZQT__.TTF", "退回遊戲路徑")
  H.eq(size(ns.Font.obj("Normal")), 16, "字級仍照 scale")
end

-- revert_to_default_restores：換過字型字級再切回預設，每個物件的字型、字級、flags 都要回到 GameFontX
-- （永恆實機 2026-12-08 測試版 3：Font 物件 SetFont 過之後 SetFontObject 蓋不掉，只靠繼承不會恢復）
do
  local ns = setup()
  ns.Font.set("hei", 1.3)
  ns.Font.set("game", 1.0)
  for _, k in ipairs(ns.Font.KINDS) do
    local gp, gs, gf = _G["GameFont" .. k]:GetFont()
    local p, s, f = ns.Font.obj(k):GetFont()
    H.eq(p .. "|" .. s .. "|" .. f, gp .. "|" .. gs .. "|" .. gf, "切回預設 " .. k .. " 回到 GameFont" .. k)
    H.eq(ns.Font.obj(k)._inherit, _G["GameFont" .. k], "切回預設 " .. k .. " 仍掛在 GameFont" .. k)
  end
  -- 改過的物件切回預設後，遊戲字型被別的插件換掉：下一次 apply（大地圖開啟）要跟上
  GameFontNormal:SetFont("Fonts\\bKAI00M.TTF", 14, "")
  ns.Font.apply()
  H.eq(path(ns.Font.obj("Normal")) .. "|" .. size(ns.Font.obj("Normal")), "Fonts\\bKAI00M.TTF|14", "改過的物件下次 apply 跟上遊戲字型")
  -- 缺檔退回（同一條 inherit 路徑）：先成功套過 kai，再換成缺檔的 hei
  ns = setup()
  ns.Font.set("kai", 1.2)
  H.missingFonts["Fonts\\bHEI00M.TTF"] = true
  ns.Font.set("hei", 1.0)
  for _, k in ipairs(ns.Font.KINDS) do   -- 每個 kind 都要回來：applyKind 在第一個 kind 就失敗，後面的物件沒被碰過
    local gp, gs = _G["GameFont" .. k]:GetFont()
    H.eq(path(ns.Font.obj(k)) .. "|" .. size(ns.Font.obj(k)), gp .. "|" .. gs, "缺檔退回後 " .. k .. " 不殘留上一次的 kai")
  end
end

-- scale_clamped
do
  local ns = setup()
  local cases = { { "x", 1.0 }, { 0.5, 0.8 }, { 2, 1.3 }, { 1.26, 1.3 }, { 1.04, 1.0 } }
  for _, c in ipairs(cases) do
    QuestMapGuideDB.font = { face = "game", scale = c[1] }
    local _, s = ns.Font.get()
    H.eq(s, c[2], "scale " .. tostring(c[1]) .. " 夾成 " .. c[2])
  end
  QuestMapGuideDB.font = { face = "bogus", scale = 1.0 }
  H.eq((ns.Font.get()), "game", "未知 face 當 game")
  QuestMapGuideDB.font = nil
  H.eq((ns.Font.get()), "game", "沒有存檔也不出錯")
end

-- available_filters_missing
do
  local ns = setup()
  H.missingFonts["Fonts\\ARKai_T.TTF"] = true
  local has = {}
  for _, k in ipairs(ns.Font.available()) do has[k] = true end
  H.eq(has.arkai, nil, "缺檔的不列入")
  H.eq(has.kai, true, "其他照列")
end

-- row_height
do
  local ns = setup()
  for _, c in ipairs({ { 1.0, 36 }, { 1.3, 47 }, { 0.8, 29 } }) do
    QuestMapGuideDB.font = { face = "game", scale = c[1] }
    H.eq(ns.Font.rowH(), c[2], "rowH scale " .. c[1])
  end
end

-- no_box_glyphs
do
  local p = io.popen("cd " .. H.dir .. " && find . -name '*.lua' -not -path './tests/*' -not -path './.git/*' -not -path './tools/*' -not -path './Data/*'")
  local bad
  for f in p:lines() do
    local h = io.open(H.dir .. "/" .. f); local src = h:read("*a"); h:close()
    src = src:gsub("%-%-[^\n]*", "")
    for _, g in ipairs({ "⚙", "▼", "✓" }) do if src:find(g, 1, true) then bad = f .. " " .. g end end
  end
  p:close()
  H.check(bad == nil, "Lua 原始碼（去註解）不含方框字元：" .. tostring(bad))
end

-- default_matches_042：預設設定下的列高與字型物件對應表
do
  local ns = setup()
  H.fire("PLAYER_LOGIN")
  ns.Panel.frame:Show()
  local f = ns.Panel.frame
  -- 逐個建立的 FontString 由 Font.fontString 指定物件；檢查 title/icon/sub 三個
  local b1
  for _, fr in ipairs(H.frames) do if fr.title and fr.sub and fr.icon then b1 = fr; break end end
  H.check(b1 ~= nil, "找到清單列")
  H.eq(b1.title._inherit._inherit, GameFontNormal, "列標題對應 GameFontNormal")
  H.eq(b1.icon._inherit._inherit, GameFontNormalLarge, "狀態圖示對應 GameFontNormalLarge")
  H.eq(b1.sub._inherit._inherit, GameFontDisableSmall, "副標對應 GameFontDisableSmall")
  H.eq(b1._height, 36, "列高 36")
  H.eq(b1.bar._height, 36, "色條高 36")
  H.eq(b1.sub._pt[5], -16, "副標偏移 -16")
  -- 搜尋框
  local sb
  for _, fr in ipairs(H.frames) do if fr._kind == "EditBox" then sb = fr end end
  H.eq(sb._fontInst._inherit, _G.ChatFontNormal, "預設不動搜尋框的字型物件（仍繼承 ChatFontNormal）")
  H.eq(sb._font, nil, "預設沒有 SetFont")
  H.eq(_G.QuestMapGuideFontSearch, nil, "不再建搜尋框專用字型物件")
  H.eq(sb._height, 20, "搜尋框預設高 20")
  H.eq(ns.Panel.VisibleRows(), 11, "預設可見列數 11")
end

-- scale_relayouts_rows：scale 變動才重排；offset 夾範圍；搜尋框高度跟著
do
  local ns = setup()
  H.fire("PLAYER_LOGIN")
  ns.Panel.frame:Show()
  local b1, sb
  for _, fr in ipairs(H.frames) do
    if fr.title and fr.sub and fr.icon and not b1 then b1 = fr end
    if fr._kind == "EditBox" then sb = fr end
  end
  ns.Font.set("hei", 1.3)
  H.eq(b1._height, 47, "scale 1.3 列高 47")
  H.eq(b1.bar._height, 47, "色條跟著")
  H.eq(sb._height, 26, "搜尋框 round(20*1.3)=26")
  H.eq(select(2, sb:GetFont()), 18, "搜尋框字級 1.3 倍（ChatFontNormal 14 → 18）")
  H.eq((sb:GetFont()), "Fonts\\bHEI00M.TTF", "搜尋框字型跟著設定")
  H.eq(sb._fontInst._inherit, _G.ChatFontNormal, "換字型也不動字型物件繼承")
  H.eq(ns.Panel.VisibleRows(), 8, "1.3 倍可見 8 列")
  local pt = b1._pt
  ns.Font.set("hei", 1.3)   -- 沒變動
  H.eq(b1._pt, pt, "scale 沒變不重排列池")
  ns.Font.set("game", 1.0)
  H.eq(b1._height, 36, "回 1.0 列高 36")
  H.eq(sb._height, 20, "搜尋框回 20")
  local cp, cs = _G.ChatFontNormal:GetFont()
  H.eq((sb:GetFont()), cp, "回預設還原樣板字型")
  H.eq(select(2, sb:GetFont()), cs, "回預設還原樣板字級")
end

-- SetFont 回傳 false（不丟錯）也算失敗
do
  local ns = setup({ font = { face = "hei", scale = 1.0 } })
  local o = ns.Font.obj("Normal")
  o.SetFont = function() return false end
  local ok, failed = ns.Font.apply()
  H.eq(ok, false, "SetFont 回 false 視為失敗")
  H.eq(failed, "hei", "回報失敗字型")
  H.eq(QuestMapGuideDB.font.face, "game", "存檔改回 game")
  H.eq(o._inherit, GameFontNormal, "退回繼承")
  local ok2, f2 = ns.Font.set("kai", 1.0)
  H.eq(ok2, false, "set 回傳 apply 的 ok")
  H.eq(f2, "kai", "set 回傳失敗字型")
  ns = setup()
  ns.Font.set("game", 1.26)
  H.eq(QuestMapGuideDB.font.scale, 1.3, "寫入時夾範圍")
  ns.Font.set("game", 0.5)
  H.eq(QuestMapGuideDB.font.scale, 0.8, "寫入時夾下限")
end

-- 明細開著時換字型：重建並重量按鈕寬度
do
  local ns = setup()
  H.fire("PLAYER_LOGIN")
  ns.Panel.frame:Show()
  WorldMapFrame:Show()
  H.check(ns.Detail.Open(9900001), "開明細")
  local before, bw = ns.Detail.BuildCount(), ns.Detail.backButton._width
  local oldMeasure = ns.Detail.backButton.fs.GetStringWidth
  ns.Detail.backButton.fs.GetStringWidth = function() return 100 end
  ns.Font.set("hei", 1.3)
  H.check(ns.Detail.BuildCount() > before, "字型變更後明細重建")
  H.check(ns.Detail.backButton._width ~= bw, "回清單鈕寬度重量")
  H.eq(ns.Detail.backButton._width, 116, "寬度 = 字串寬 + 16")
end

-- 預設下大地圖每次開啟都呼叫 apply：沒變就不通知（不重建明細），有變才通知一次
do
  local ns = setup()
  H.fire("PLAYER_LOGIN")
  ns.Panel.frame:Show()
  WorldMapFrame:Show()
  H.check(ns.Detail.Open(9900001), "開明細")
  local n = ns.Detail.BuildCount()
  ns.Font.apply(); ns.Font.apply()
  H.eq(ns.Detail.BuildCount(), n, "連續兩次 apply 沒變 → 明細 0 次重建")
  ns.Font.set("hei", 1.3)
  H.eq(ns.Detail.BuildCount(), n + 1, "字型變更 → 明細重建 1 次")
  ns.Font.apply()
  H.eq(ns.Detail.BuildCount(), n + 1, "變更後再 apply 沒變 → 不再重建")
  -- 別的插件換了遊戲字型（GetFont 路徑變）也算變更
  GameFontNormal:SetFont("Fonts\\ARKai_T.TTF", 12, "")
  ns.Font.apply()
  H.eq(ns.Detail.BuildCount(), n + 2, "遊戲字型路徑變了 → 重建 1 次")
  -- 失敗一定通知（設定頁的錯誤訊息靠它）
  local notified = 0
  ns.Font.onChange(function(ok) if ok == false then notified = notified + 1 end end)
  ns.Font.obj("Normal").SetFont = function() return false end
  QuestMapGuideDB.font.face = "kai"
  ns.Font.apply(); ns.Font.apply()
  H.eq(notified, 2, "失敗的 apply 每次都通知")
end
