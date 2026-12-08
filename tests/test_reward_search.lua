-- 獎勵名稱搜尋：搜物品名找到會給它的任務（全域與目前地圖同一條規則）；列的內容不變
local function setup(opts)
  opts = opts or {}
  H.reset({ locale = opts.locale or "zhTW" })
  QMG_Data, QMG_Meta = nil, nil
  dofile(H.dir .. "/tools/fixtures/export_v2_small.lua")
  local wm = H.widget("Frame")
  wm.GetMapID = function() return 1429 end
  wm.OnMapChanged = function() end
  _G.WorldMapFrame = wm; H.installed.WorldMapFrame = true
  _G.C_Map = { GetMapInfo = function(id) return { mapID = id, mapType = 3 } end }; H.installed.C_Map = true
  _G.hooksecurefunc = function(t, name, fn)
    local old = t[name]
    t[name] = function(...) if old then old(...) end fn(...) end
  end
  H.installed.hooksecurefunc = true
  _G.issecretvalue = function() return false end; H.installed.issecretvalue = true
  local client = {}
  _G.C_Item = { GetItemInfo = function(id) return client[id] end }; H.installed.C_Item = true
  local ns = H.load(H.tocFiles("QuestMapGuide_Forever.toc"))
  H.fire("ADDON_LOADED", "QuestMapGuide")
  -- 任務 1792 獎勵 6975；opts.onMap 時掛在 1429，否則只在 1453
  local D = ns.Data
  local rec = { n = { zh = "旋風任務", en = "Whirl Quest" }, lv = 10, min = 5, s = {}, e = {}, prev = {}, next = {},
    excl = {}, maps = { opts.onMap and 1429 or 1453 }, ri = { { 6975, 1, false } }, t = 0 }
  local oq, oids, omap, oname = D.quest, D.questIds, D.byMap, D.itemName
  D.quest = function(id) if id == 1792 then return rec end return oq(id) end
  D.questIds = function() local t = { 1792 }; for _, v in ipairs(oids()) do t[#t + 1] = v end return t end
  D.byMap = function(m)
    local t = {}; for _, v in ipairs(omap(m)) do t[#t + 1] = v end
    if opts.onMap and m == 1429 then t[#t + 1] = 1792 end
    return t
  end
  if opts.packed ~= false then D.itemName = function(id) if id == 6975 then return "旋風之斧" end return oname(id) end
  else D.itemName = function() return nil end end
  if opts.client then client[6975] = opts.client end
  ns.Panel.Refresh(1429)
  return ns, client
end
local function ids(ns) local t = {} for i, r in ipairs(ns.Panel.Rows()) do t[i] = r.questId end return t end
local function has(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end

do  -- search_by_packed_reward
  local ns = setup()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "search_by_packed_reward：用內建名稱搜到別張地圖的任務")
end
do  -- search_by_client_reward
  local ns = setup({ packed = false, client = "旋風之斧" })
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "search_by_client_reward：只有用戶端名稱也命中")
end
do  -- search_on_map_entry_same_rule
  local ns = setup({ onMap = true })
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "search_on_map_entry_same_rule：目前地圖的任務也命中")
end
do  -- no_name_no_match
  local ns = setup({ packed = false })
  ns.Panel.SetTab("all")
  local ok = pcall(ns.Panel.SetSearch, "旋風之斧")
  H.check(ok, "no_name_no_match：沒有名稱不報錯")
  H.check(not has(ids(ns), 1792), "no_name_no_match：沒有名稱不命中")
end
do  -- pattern_chars_safe
  local ns = setup()
  ns.Panel.SetTab("all")
  H.check(pcall(ns.Panel.SetSearch, "[%"), "pattern_chars_safe：搜 [% 不報錯")
  H.check(pcall(ns.Panel.SetSearch, "%"), "pattern_chars_safe：搜 % 不報錯")
end
do  -- rows_unchanged
  local ns = setup()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風任務")
  local byName
  for _, r in ipairs(ns.Panel.Rows()) do if r.questId == 1792 then byName = r end end
  ns.Panel.SetSearch("旋風之斧")
  local byReward
  for _, r in ipairs(ns.Panel.Rows()) do if r.questId == 1792 then byReward = r end end
  H.check(byName and byReward, "rows_unchanged：兩種搜法都有那一列")
  if byName and byReward then
    for _, k in ipairs({ "name", "npc", "x", "y", "mapName", "status", "lv", "offMap" }) do
      H.eq(byReward[k], byName[k], "rows_unchanged：欄位 " .. k .. " 相同")
    end
    H.eq(byReward.reward, nil, "rows_unchanged：列沒有獎勵欄位")
  end
end
do  -- rewardText
  local ns = setup()
  H.eq(ns.Panel.rewardText(1792, ns.Data.quest(1792)), "旋風之斧", "rewardText：packed 名稱小寫串")
end
do  -- client_name_invalidates：只丟獎勵欄，不 ResetSteps、不重建 zh/en/st
  local ns, client = setup({ packed = false })
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(not has(ids(ns), 1792), "client_name_invalidates：還沒快取不命中")
  local b0 = ns.Panel.IndexBuilds()
  local resets, orig = 0, ns.Filter.ResetSteps
  ns.Filter.ResetSteps = function(...) resets = resets + 1; return orig(...) end
  H.fire("GET_ITEM_INFO_RECEIVED", 99999, true)
  H.eq(ns.Panel.IndexBuilds(), b0, "client_name_invalidates：無關物品不動索引")
  client[6975] = "旋風之斧"
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true)
  H.check(has(ids(ns), 1792), "client_name_invalidates：有搜尋字時事件後畫面自動更新")
  ns.Panel.SetSearch("旋風之斧x"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "client_name_invalidates：下次搜尋用新名稱")
  H.eq(resets, 0, "client_name_invalidates：沒有呼叫 Filter.ResetSteps")
  H.eq(ns.Panel.IndexBuilds(), b0, "client_name_invalidates：沒有重建 zh/en/st 索引")
end
do  -- packed_names_skip_client：全有內建名稱時建索引不呼叫 GetItemInfo
  local ns = setup()
  local calls = 0
  _G.C_Item.GetItemInfo = function(id) if ns.Data.itemName(id) then calls = calls + 1 end end   -- 只數有內建名稱的 id
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.eq(calls, 0, "packed_names_skip_client：有內建名稱的獎勵零次 GetItemInfo")
  H.check(has(ids(ns), 1792), "packed_names_skip_client：仍命中")
end
do  -- search_hint_text
  local ns = setup()
  H.eq(ns.L("searchHint"), "搜尋任務、NPC 或獎勵名稱", "search_hint_text：zh")
  local ne = setup({ locale = "enUS" })
  H.eq(ne.L("searchHint"), "Search quest, NPC or reward", "search_hint_text：en")
end

local function timerOn()
  local T = { fns = {} }
  _G.C_Timer = { After = function(d, fn) T.fns[#T.fns + 1] = fn end }; H.installed.C_Timer = true
  function T.run() local f = T.fns; T.fns = {}; for _, fn in ipairs(f) do fn() end end
  return T
end
do  -- burst_coalesces：50 個事件、一次重建
  local ns, client = setup({ packed = false })
  local T = timerOn()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  client[6975] = "旋風之斧"
  local rebuilds, orig = 0, ns.Panel.rewardText
  local calls = 0
  _G.C_Item.GetItemInfo = function(id) calls = calls + 1; return client[id] end
  for _ = 1, 50 do H.fire("GET_ITEM_INFO_RECEIVED", 6975, true) end
  H.eq(#T.fns, 1, "burst_coalesces：50 個事件只排一個計時器")
  H.check(not has(ids(ns), 1792), "burst_coalesces：計時器前不重建")
  T.run()
  H.check(has(ids(ns), 1792), "burst_coalesces：計時器後命中")
  H.eq(calls, 1, "burst_coalesces：一次重建只問一次用戶端")
end
do  -- success_false_ignored
  local ns, client = setup({ packed = false })
  local T = timerOn()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  client[6975] = "旋風之斧"
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, false)
  H.eq(#T.fns, 0, "success_false_ignored：success=false 不排重建")
  H.check(not has(ids(ns), 1792), "success_false_ignored：畫面不變")
end
do  -- no_requery_loop：沒解析的 id 三次重建最多問一次
  local ns = setup({ packed = false })
  local calls = 0
  _G.C_Item.GetItemInfo = function(id) if id == 6975 then calls = calls + 1 end end
  ns.Panel.SetTab("all")
  for i = 1, 3 do
    ns.Panel.InvalidateIndex(); ns.Panel.SetSearch("旋風之斧" .. i)
  end
  H.eq(calls, 1, "no_requery_loop：三次重建 GetItemInfo 只呼叫一次")
end
do  -- scroll_kept：背景到貨不重設捲動位置
  local ns, client = setup({ packed = false })
  local T = timerOn()
  local D = ns.Data
  local oq, oids = D.quest, D.questIds
  D.questIds = function() local t = oids(); for i = 1, 60 do t[#t + 1] = 8000000 + i end return t end
  D.quest = function(id)
    if id >= 8000000 then return { n = { en = "Bulk " .. id }, lv = 20 + (id - 8000000), min = 1, s = {}, e = {}, maps = { 1453 }, ri = { { 6975, 1, false } } } end
    return oq(id)
  end
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("bulk")
  H.check(#ns.Panel.Rows() >= 60, "scroll_kept：搜 bulk 有 60 列")
  ns.Panel.frame._scripts.OnMouseWheel(ns.Panel.frame, -2)
  local off = ns.Panel.Offset()
  H.check(off > 0, "scroll_kept：捲得動")
  client[6975] = "旋風之斧"
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true)
  T.run()
  H.eq(ns.Panel.Offset(), off, "scroll_kept：背景到貨後捲動位置保留")
end

do  -- late_event_rearms：搜尋清空後晚到的事件不能被丟掉
  local ns, client = setup({ packed = false })
  local T = timerOn()
  local D = ns.Data
  local oq, oids = D.quest, D.questIds
  D.questIds = function() local t = oids(); t[#t + 1] = 1793; return t end
  D.quest = function(id)
    if id == 1793 then return { n = { zh = "第二任務", en = "Second" }, lv = 11, min = 5, s = {}, e = {}, maps = { 1453 }, ri = { { 6976, 1, false } } } end
    return oq(id)
  end
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")   -- 問了 A=6975、B=6976
  ns.Panel.SetSearch("")
  client[6975] = "旋風之斧"; client[6976] = "烈焰之刃"
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true); T.run()
  H.fire("GET_ITEM_INFO_RECEIVED", 6976, true); T.run()
  ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "late_event_rearms：A 的名稱命中")
  ns.Panel.SetSearch("烈焰之刃")
  H.check(has(ids(ns), 1793), "late_event_rearms：B（晚到事件）的名稱命中")
end

-- 第二個任務：rec 給 questId、獎勵 itemId；回傳還原用的 D
local function addQuest(ns, qid, itemId)
  local D = ns.Data
  local oq, oids = D.quest, D.questIds
  D.questIds = function() local t = oids(); t[#t + 1] = qid; return t end
  D.quest = function(id)
    if id == qid then return { n = { zh = "任務" .. qid, en = "Q" .. qid }, lv = 11, min = 5, s = {}, e = {}, maps = { 1453 }, ri = { { itemId, 1, false } } } end
    return oq(id)
  end
end
local function countCalls(client, target)
  local c = { n = 0 }
  _G.C_Item.GetItemInfo = function(id) if id == target then c.n = c.n + 1 end return client[id] end
  return c
end

do  -- shared_id_all_quests：同一個未內建 id 的兩個任務都命中，只問一次
  local ns, client = setup({ packed = false, client = "旋風之斧" })
  addQuest(ns, 1793, 6975)
  local c = countCalls(client, 6975)
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "shared_id_all_quests：第一個任務命中")
  H.check(has(ids(ns), 1793), "shared_id_all_quests：第二個任務也命中")
  H.eq(c.n, 1, "shared_id_all_quests：GetItemInfo 只呼叫一次")
end
do  -- recheck_nil_heals：到貨後重問還是 nil，下一個事件仍能補上
  local ns, client = setup({ packed = false })
  local T = timerOn()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true); T.run()   -- 重問：用戶端快取還沒好
  H.check(not has(ids(ns), 1792), "recheck_nil_heals：第一次重問還是沒名字")
  client[6975] = "旋風之斧"
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true); T.run()
  H.check(has(ids(ns), 1792), "recheck_nil_heals：第二個事件後命中")
end
do  -- query_bound：一直說到貨卻一直給 nil，每個 id 最多問 4 次、計時器有上限
  local ns, client = setup({ packed = false })
  local T = timerOn()
  local c = countCalls(client, 6975)
  local runs = 0
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  for i = 1, 30 do
    H.fire("GET_ITEM_INFO_RECEIVED", 6975, true)
    runs = runs + #T.fns; T.run()
    if i % 5 == 0 then ns.Panel.InvalidateIndex(); ns.Panel.SetSearch("旋風之斧" .. i); ns.Panel.SetSearch("旋風之斧") end
  end
  H.check(c.n <= 4, "query_bound：GetItemInfo 最多 4 次（實際 " .. c.n .. "）")
  H.check(runs <= 3, "query_bound：計時器最多跑 3 次（實際 " .. runs .. "）")
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true)
  H.eq(#T.fns, 0, "query_bound：放棄後事件不再排計時器")
end
do  -- known_name_survives_invalidate：已知名稱不因失效重問，仍命中
  local ns, client = setup({ packed = false, client = "旋風之斧" })
  local T = timerOn()
  addQuest(ns, 1793, 6976)   -- 另一個沒名字的 id，用它的事件觸發只丟獎勵欄
  local c = countCalls(client, 6975)
  ns.Panel.InvalidateIndex()
  ns.Panel.SetTab("all"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "known_name_survives_invalidate：先命中")
  ns.Panel.InvalidateIndex(); ns.Panel.SetSearch("旋風之斧x"); ns.Panel.SetSearch("旋風之斧")
  H.check(has(ids(ns), 1792), "known_name_survives_invalidate：InvalidateIndex 後仍命中")
  H.fire("GET_ITEM_INFO_RECEIVED", 6976, true); T.run()
  H.check(has(ids(ns), 1792), "known_name_survives_invalidate：只丟獎勵欄後仍命中")
  H.fire("GET_ITEM_INFO_RECEIVED", 6975, true)
  H.eq(#T.fns, 0, "known_name_survives_invalidate：已知名稱的事件不排計時器")
  H.eq(c.n, 1, "known_name_survives_invalidate：已知名稱不再問用戶端")
end
