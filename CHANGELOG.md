# Changelog

每個版本一段，標題是 `## <版本>`；段內小標用 `###`。從 0.3.0 起英文在上、中文在下，中間用 `---` 分隔。發版時 GitHub Release 與 CurseForge 的更新說明取自對應的段落。

## 0.5.1

- Quest data refresh (2026-12-20). Added 5 quests, including the level 60 quests "You're Hired!" and "Special Deliveries" for both factions, and updated 316 others: minimum levels for 195 quests, quest levels, start and turn-in NPCs, prerequisites and mutually exclusive quests.
- 53 more quests have a known quest giver (6,064 → 6,117).
- Dungeon guide: added 3 entries found in the current game client (Hyjal Summit 海加爾山之巔, 地深獸穴 and 阿克蒙德殞落之地), 55 in total.
- Added Traditional Chinese names for 83 NPCs, recorded in game.

---

- 任務資料更新（2026-12-20）。新增 5 個任務，包含聯盟與部落的 60 級任務「你被雇用了！」「特別快遞」；另外更新 316 個任務：補上 195 個任務的最低等級，並修正任務等級、起點與交付 NPC、前後置與互斥關係
- 查得到接取點的任務多了 53 個（6,064 → 6,117）
- 副本指南：新增目前遊戲客戶端資料裡的 3 個副本（海加爾山之巔、地深獸穴、阿克蒙德殞落之地），共 55 個
- 補上 83 個 NPC 的繁體中文名稱（遊戲內紀錄）

## 0.5.0

### Font settings

- New settings page under Options → AddOns, and a standalone window with `/qmg config`. Pick the font for the panel and quest detail: follow the game (default), or one of the Chinese fonts built into the client (Kai, Hei, Hei bold, bLEI00D, AR Kai). Text size goes from 80% to 130%. Settings are saved per account.
- With "Follow game" at 100% the panel looks exactly as before, and still follows the game font when another addon changes it.
- "Reset" returns the font and size to the defaults.

### Search by reward

- The search box also matches reward item names, so searching an item finds the quests that give it (for example 旋風之斧). Item names are bundled for about 2,650 rewards; other rewards become searchable once the game client has loaded them.

### Data update

- Quest data re-exported on 2026-12-08 with reward item names.

---

### 字型設定

- 新增設定頁，在「選項 → 插件」裡，也可以用 `/qmg config` 開獨立視窗。可替面板與任務明細選字型：跟隨遊戲（預設），或遊戲內建的中文字型（楷體、黑體、黑體粗、bLEI00D、AR 楷體）；字級 80% 到 130%。設定存在帳號裡
- 「跟隨遊戲」加 100% 時，外觀跟以前完全一樣；其他插件換了遊戲字型時照樣跟著變
- 「恢復預設」把字型與字級改回預設

### 用獎勵搜尋

- 搜尋框也比對獎勵物品名稱，搜物品就能找到給這個物品的任務（例如旋風之斧）。約 2,650 種獎勵物品的名稱已內建，其他物品在遊戲載入過之後也搜得到

### 資料更新

- 任務資料於 2026-12-08 重新匯出，加入獎勵物品名稱

## 0.4.2

### Fixes

- "Exclude the other faction" now hides quests that only one faction can take, even when the official data does not list a faction for them. About 3,000 quests gained a faction, worked out from the race requirements in Questie and classic-db.
- A quest open to every race of one faction is now stored as that faction only, so the Skyborne races are no longer filtered out by older race lists that predate them.

---

### 修正

- 勾選「排除另一陣營」後，只有單一陣營能接的任務現在會被隱藏，包括官方資料沒有標陣營的任務。約 3,000 個任務補上了陣營，由 Questie 與 classic-db 的種族限制推導
- 開放給某陣營所有種族的任務改成只記陣營，天裔精靈不會再被缺少新種族的舊種族清單擋掉

## 0.4.1

### Data update

- Quest data re-exported on 2026-12-04 with the latest official data, Questie and the author's in-game records (83 new Chinese NPC names, 82 new in-game records).
- Removed 36 quests that the official quest list no longer includes: six quests (The Eyes of the Spire, The Weight of the World, The Path of Frost, A Kingly Tribute, Blood Pact, and Heart of Flesh, Heart of Stone), six variants each.
- Added four quests learned from in-game records (「密封的箱子」, no English name yet).

---

### 資料更新

- 任務資料於 2026-12-04 重新匯出，併入最新的官方資料、Questie 與作者的遊戲紀錄（新增 83 個 NPC 中文名稱、82 筆遊戲紀錄）
- 拿掉官方任務清單已不再列出的 36 個任務：黑石塔之眼、世界之重、冰霜之徑、國王的獻禮、血之契印、血之心，石之心，各 6 個版本
- 新增 4 個從遊戲紀錄得知的「密封的箱子」任務

## 0.4.0

### Dungeons

- New "Dungeon" menu at the top right of the panel: pick any of the 52 dungeons and raids, sorted by recommended level, to see its bosses and quests, even outside the dungeon. Closing and reopening the map returns to the current map.
- Inside a dungeon, the panel switches to that dungeon's guide automatically (Forever has no dungeon maps): bosses (scroll with the mouse wheel when there are many) and the quests linked to it, with the usual tabs. The search box and checkboxes are hidden in the guide, so low-level, holiday and completed quests are always listed there; class, faction and profession exclusions still follow your settings.
- The bundled data now links 924 quests to their dungeons; the quest detail shows a "Dungeon:" line that opens the dungeon guide.
- In-game records also note the dungeon when a quest objective progresses inside it.

### Quest rewards

- On login, rewards of the quests in your quest log are read from the log and saved to your in-game records when the bundled data has none (for example quests accepted before the records existed). Fixed rewards whose item link the game does not provide are read from the item ID instead.

### Sharing quests in chat

- Shift-click a quest row in the panel, or the quest title in the detail, to paste it into chat. Quests in your quest log are pasted as a clickable quest link; other quests are pasted as plain text "[quest name]", because the server turns links to quests outside your log into plain text.

### Fixes

- Clicking QuestMapGuide in the minimap add-on menu now opens and closes the world map (it used to only print the command list).
- "Show completed" can be ticked on every tab; ticking it on another tab switches to the "All" tab.

---

### 副本

- 面板右上角新增「副本」選單：52 個地城與團隊副本依建議等級排列，選了就看那個副本的首領與任務，人在野外也能看。關掉地圖再打開會回到目前地圖。
- 人在副本裡打開地圖時，面板會自動切到該副本的指南（永恆沒有副本地圖）：列出首領（多的時候用滑鼠滾輪捲動）和關聯的任務，分頁跟平常一樣。副本指南裡沒有搜尋框與勾選框，所以低等、節慶與已完成的任務一律列出；排除職業、陣營與專業照你的設定。
- 內建資料把 924 個任務對應到副本；任務明細多一列「副本：XXX」，點了切到副本指南。
- 遊戲紀錄會在副本裡推進任務目標時，記下是哪個副本。

### 任務獎勵

- 登入時會讀任務日誌裡各任務的獎勵；內建資料沒有獎勵的任務（例如紀錄功能上線前就接的任務），會存進遊戲紀錄。遊戲沒有提供物品連結的固定獎勵，改用物品編號記錄。

### 任務貼到聊天

- 按住 Shift 點面板的任務列，或明細最上面的任務名稱，就會貼進聊天輸入框。在任務日誌裡的任務貼成可點的任務連結；其他任務貼純文字「[任務名稱]」，因為伺服器會把日誌外任務的連結轉成純文字。

### 修正

- 點小地圖插件選單裡的「任務地圖指南」，現在會開關世界地圖（原本只會印出指令說明）。
- 「顯示已完成」每個分頁都能勾；在其他分頁勾下去會切到「全部」分頁。

## 0.3.0

### Data update

- The bundled quest data adds a new source, Questie (QuestieDB), which fills in missing quest starts and turn-in NPCs with coordinates. Quests without a start dropped from 2,708 to 343.
- Merge priority for the quest data: author corrections > in-game records > official > Questie > CMaNGOS classic-db.
- Map markers now prefer Questie spawn points, which fixes about 340 NPCs near zone borders that were marked on the neighbouring map.
- Starts, turn-in NPCs and learned Chinese NPC names recorded in game by the author are now merged into the bundled data.
- Data sources and licence status are in NOTICE; the Questie version used is recorded in `QMG_Meta.questieCommit`.

### In-game records

- When you accept or turn in a quest, the addon records the start and turn-in NPC, your position at the time, the rewards, and any follow-up quest the same NPC offers right after you turn it in. The records stay in your local save file (`QuestMapGuideDB.obs`); the addon sends nothing on its own.
- Fields missing from the bundled data are filled from your records, and those parts of the quest detail are labelled "(recorded in game)"; follow-ups that mix bundled and recorded quests are labelled "(includes game records)". Values the bundled data already has are never overwritten.
- Quests that are not in the bundled data appear in the list and in search once you have accepted them.
- New `/qmg obs`: prints how many quests have been recorded.
- The author uses their own records to improve the bundled data; if you would like to help, please email support@augustusw.com.

---

### 資料更新

- 內建任務資料加入新的來源 Questie（QuestieDB），補上原本缺少的任務起點與交任務 NPC 及座標。缺起點的任務從 2708 個降到 343 個。
- 任務資料合併時的優先順序：作者校正 > 遊戲紀錄 > 官方 > Questie > CMaNGOS classic-db。
- 地圖標記改成優先用 Questie 的生成點，修正約 340 個 NPC 在區域交界處被標到隔壁地圖的問題。
- 作者在遊戲中實際記錄到的起點、交任務 NPC 與學到的 NPC 中文名稱，也已併入內建資料。
- 資料來源與授權狀態見 NOTICE；這次 Questie 的版本記在 `QMG_Meta.questieCommit`。

### 遊戲紀錄

- 插件會在你接任務與交任務時，記下任務起點與交任務的 NPC、你當下的位置、獎勵，以及交完任務後同一個 NPC 給的後續任務。記錄只存在本機存檔（`QuestMapGuideDB.obs`），插件不會自行傳送。
- 內建資料缺少的欄位會用你的遊戲紀錄補上，明細裡補上的段落會標示「（遊戲紀錄）」；後續任務同時有內建與紀錄時標示「（含遊戲紀錄）」。內建資料有的值不會被覆蓋。
- 內建資料沒有的任務，只要你接過，也會出現在清單與搜尋裡。
- 新增 `/qmg obs`：顯示目前記錄了幾個任務。
- 作者用自己的遊戲紀錄補強內建資料；願意一起協助精進資料的玩家，歡迎來信 support@augustusw.com。

## 0.2.0

### 節慶任務

- 節慶任務（季節性、新年慶典、仲夏）在名稱後標示「節慶」，暗月馬戲團的任務標示「暗月」；任務也有類型時兩個都標，類型在前，例如「(地下城) (節慶)」。清單、搜尋結果與明細標題都會顯示
- 新增勾選「顯示節慶任務」，預設不勾：沒勾時，還沒接的節慶任務不列在清單、不算進分頁數字、也搜尋不到（跟「顯示低等任務」一樣）。已在任務日誌裡或已完成的節慶任務照常列出。設定存在角色存檔
- 地圖標記不受篩選影響：從清單或明細連結打開的任務，一律在地圖上標出起點
- 暗月馬戲團的任務只標示，不受「顯示節慶任務」影響（其他篩選照常適用）
- 篩選勾選框改成兩欄平分面板寬，標籤過長時截斷，不會壓到旁邊的勾選框

### 任務日誌連動

- 在遊戲的任務日誌點一個任務，面板會切到那個任務：開啟明細、在地圖上標出起點，跟在清單點那一列一樣。任務不在插件資料裡就不動作；地圖沒開時先記下，打開地圖再切換。永遠開啟，沒有設定

### 修正

- 任務明細的獎勵物品有時只剩一格品質色、看不到圖示，已修正
- 任務明細的獎勵物品支援 Shift＋左鍵把物品連結貼進聊天、Ctrl＋左鍵試穿，跟背包物品一樣
- 地圖起點標記加深色底，在亮色地圖上也看得清楚
- 起點標記改畫在遊戲自己的地圖標記與覆蓋層之上（有些任務，例如知識試煉，點了起點看不到標記）
- 新增 `/qmg pins`：印出目前標記的任務、地圖與座標，回報「點了沒有標記」時使用

---

### Holiday quests

- Holiday quests (seasonal, Lunar Festival, Midsummer) get a "Holiday" tag after the name, and Darkmoon Faire quests get a "Darkmoon" tag. When a quest also has a type tag, both are shown with the type first, for example "(Dungeon) (Holiday)". The tags appear in the list, in search results and in the detail title.
- New checkbox "Show holiday quests", off by default. While it is off, holiday quests you have not accepted are left out of the list, the tab counts and search results, the same way "Show low-level quests" works. Holiday quests in your quest log or already completed are still listed. The setting is saved per character.
- The map marker is not affected by the filter: a quest opened from the list or from a link in the detail view always gets its start marked.
- Darkmoon Faire quests are only tagged and are not affected by "Show holiday quests" (the other filters still apply).
- The filter checkboxes now split the panel width into two equal columns, and long labels are cut short instead of running into the next checkbox.

### Quest log link

- Clicking a quest in the game's quest log switches the panel to that quest: the detail opens and its start is marked on the map, just like clicking the row in the list. Quests that are not in the addon's data are ignored; if the map is closed, the selection is kept and applied when the map opens. Always on, no setting.

### Fixes

- Reward items in the quest detail sometimes showed only a block of quality colour instead of the icon; fixed.
- Reward items in the quest detail now support Shift+left-click to put the item link into chat and Ctrl+left-click to try it on, the same as bag items.
- The start marker on the map now has a dark backing, so it stays readable on bright map areas.
- The start marker is now drawn above the game's own map markers and overlays (on some quests, such as the Trial of Knowledge chain, the marker was not visible).
- New `/qmg pins`: prints the marked quest, the map and the marker coordinates, for reporting a missing marker.

## 0.1.0-beta1

首次公開的測試版。永恆（1.60.1）客戶端用；資料為離線資料，實際以遊戲為準。

### 功能

- 世界地圖旁的面板，列出目前區域地圖上的任務；分頁：未接、日誌中、已完成、全部，標題顯示「可接 N／共 M」
- 每列有狀態圖示（可接、進行中、已完成）、任務等級與難度顏色、起點 NPC 與座標；清單依任務等級由低到高排序，任務名稱後標示類型（地下城、團隊、精英、PvP 等）
- 篩選：排除其他職業、其他專業、另一陣營（也會排除另一陣營種族限定的任務）；可選擇顯示已完成。前置任務未完成或同組任務已完成的任務會淡化
- 搜尋框：搜任務中文名、英文名與起點 NPC 名稱，範圍是全部任務，最多顯示 200 筆
- 點任務列：地圖上標出起點，並開啟任務明細（仿遊戲任務視窗：描述、獎勵物品、金錢、經驗值、前置與後續任務、限制）；獎勵物品滑鼠指向可看物品提示
- 起點若在別張地圖，點起點會先切換地圖再標出起點
- 在繁體中文客戶端學習 NPC 名稱，只存在本機存檔（詳見 README 的「隱私」）
- 指令：`/qmg probe` 檢查 API 是否存在、`/qmg stats` 顯示資料筆數與記憶體用量

### 可讀性

- 配色加深，文字在面板與明細上更清楚
- 清單上方的分頁改為按鈕
- 滑鼠移到任務列時整列高亮
- 起點整行可以點，前面有遊戲的黃色「!」；地圖標記與清單的可接任務也改用同一個黃色「!」
- 座標格式改為「NPC · 地圖名(x, y)」
- 面板加寬到 360，起點顯示完整

---

First public beta. For the Forever (1.60.1) client; the data is offline and the game is always the final authority.

### Features

- A panel beside the world map listing the quests on the current zone map. Tabs: open, in log, done, all; the header shows "Available N / M".
- Each row shows a status icon (available, in progress, completed), quest level with difficulty colour, the starting NPC and coordinates. The list is sorted by level, lowest first, and a quest-type tag (Dungeon, Raid, Elite, PvP, ...) follows the name.
- Filters: hide other classes, other professions and the other faction (this also hides quests limited to the other faction's races); completed quests can be shown. Quests whose prerequisite is unfinished, or whose group was already completed, are dimmed.
- Search box: matches quest names (zhTW and English) and starting NPC names across all quests, up to 200 results.
- Selecting a row marks the starting point on the map and opens the quest detail, laid out like the game's quest window: description, reward items, money, experience, prerequisites and follow-ups, restrictions. Reward items show the item tooltip on hover.
- Selecting a start on another map switches to that map first, then marks it.
- On Traditional Chinese clients the addon learns NPC names; they stay in the local save file only (see Privacy in the README).
- Commands: `/qmg probe` checks which APIs exist, `/qmg stats` prints the data size and memory use.

### Readability

- Darker colours so text is clearer on the panel and the detail view.
- The tabs above the list are now buttons.
- Hovering a quest row highlights the whole row.
- The start line is fully clickable and starts with the game's yellow "!"; the map marker and available quests in the list use the same yellow "!".
- Coordinates are written as "NPC · map(x, y)".
- The panel is wider (360) and the start line is shown in full.
