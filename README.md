# Spire Mobile

Godot 4.4 手機橫式爬塔卡牌遊戲（基準解析度 1280×720，其他螢幕比例會自動延展版面；專案設定為感應式橫向）。12 層、一位 Boss，所有畫面皆以程式碼建構，音效由程式合成；美術為程式生成的向量圖（SVG），無外部素材。

## 內容
- 卡牌 23 張（含升級版 `+`）、敵人 9 種（含 3 精英、1 Boss）、遺物 8 種、藥水 6 種、事件 6 種
- 地圖節點：戰鬥／精英／休息（回血、鍛造、移除）／商店／事件／Boss
- 存檔續玩（`user://save.json`，在地圖畫面自動存檔）與遊玩紀錄（`user://meta.json`）

## 執行與測試
```
godot --path .                          # 執行遊戲
godot --headless --import               # 首次或新增 class_name 後需要
godot --headless res://tests_battle.tscn   # 自動測試（戰鬥、機器人整局、存檔、各畫面）
```

## 匯出到 Android
`export_presets.cfg` 已有 Android 預設。需要：Godot 匯出範本、Android SDK、JDK，
並在編輯器 *Editor Settings → Export → Android* 設定 SDK 路徑與 keystore，
再把 `package/unique_name` 改成你自己的套件名稱後：
```
godot --headless --export-debug Android build/spire-mobile.apk
```

## 美術
`assets/art/` 的 SVG（敵人與玩家、23 張牌插圖、遺物／藥水／狀態／節點圖示、場景背景）由 `tools/` 內的 Python 產生：
```
python3 tools/gen_art.py     # 重新產生全部 SVG（不需額外套件）
godot --headless --import    # 讓 Godot 匯入
```
- `tools/art_chars.py` 角色　`tools/art_cards.py` 卡牌插圖　`tools/art_icons.py` 圖示與背景
- Godot 的 SVG 載入器不支援濾鏡，因此只用形狀、漸層與描邊
- 預覽：`godot --path . res://tools/screenshots.tscn -- <輸出資料夾>`（需顯示器或 Xvfb）會把各畫面存成 PNG

## 結構
- `data/*.json`：卡牌、敵人、遺物、藥水、事件資料（改數值只需改這裡；卡牌的 `upgrade` 區塊會自動產生 `<id>+`）
- `scripts/core/`：純邏輯（`battle.gd` 單場戰鬥、`game.gd` 一局流程與存檔、`data.gd`、`sfx.gd`）
- `scripts/ui/`：各畫面，`main.gd` 負責切換

## 戰鬥動畫
出牌（手牌飛向目標、斬擊/光圈特效、玩家突進）、抽牌發牌、回合結束棄牌、敵人逐一行動（突進+斬擊+即時扣血）、敵人死亡淡出。
動畫播放期間輸入鎖定；`BattleUI.instant=true`（headless 預設）跳過動畫，邏輯不變。截圖：`tools/anim_shots.tscn`。

## 進度（見 tools/ROADMAP.md）
- 三幕、分岔地圖、40+ 張牌、20+ 遺物、11 種藥水、30+ 敵人（含 6 個 Boss）、事件、詛咒、狀態牌。
- 操作：點牌→點敵人，或把牌拖到敵人/上方打出；抽/棄/消耗牌堆可點開檢視。
- 工具：`tools/act_shots.tscn`（第2/3幕畫面）、`tools/drag_shots.tscn`（模擬拖曳）、`tools/anim_shots.tscn`、`tools/gallery.tscn`。
