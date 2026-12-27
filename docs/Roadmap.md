# KritaCL 開發路線圖

這份整理對應 v0.30.0 和 [GitHub 議題](https://github.com/jason920612/KritaCL/issues) #1–#41。優先級沿用議題標題。下列順序依技術相依關係安排，進度以可重現的測試為準。

## 已能驗收的部分

| 需求 | v0.30.0 可重現的結果 | 仍有的限制 |
|---|---|---|
| [#1 A4 插畫往返](https://github.com/jason920612/KritaCL/issues/1) | [直式與橫式 A4 測試](../tests/a4_interop.cl)經原版 Krita 重存兩次，保留 300 ppi、兩層及一張透明度遮罩。[開檔失敗測試](../tests/a4_kra.cl)保護目前作品、選區和復原紀錄。 | 僅驗收指定的 sRGB RGBA8 工作流程。 |
| [#3 大型畫布](https://github.com/jason920612/KritaCL/issues/3) | [3840 × 2160 測試](../tests/uhd.cl)覆蓋四角筆跡、魔棒與遮罩，包含旋轉、裁切、縮放、復原及 ORA 和 PNG 重開。 | 每邊 4096 像素、總計 9,437,184 像素。仍不支援 A3 300 ppi 和 8K。 |
| [#7 KRA 續編](https://github.com/jason920612/KritaCL/issues/7) | [雙向相容表](KRA.md)列出資料保留範圍。透明背景匯出時不再多一層隱藏白紙。 | 目前仍需匯出副本。安全存回、逐項提示損失及更多原生節點尚未完成。 |

執行 `make check` 可跑畫布及檔案測試。已安裝原版 Krita 的 Mac 另執行 `make interop`。用 `make example` 建立兩層的 `build/aurora-300ppi.kra`，可自行試畫後回到 Krita 檢查遮罩。

## P0　先讓大型文件能穩定編輯

### 先做 [#2 按需配置圖塊](https://github.com/jason920612/KritaCL/issues/2)

[目前引擎](../src/paint.cl)用 64 × 64 圖塊記錄哪些區域要更新，像素與復原快照仍使用連續平面。單一 A4 圖層有 8,699,840 個像素，全幅 BGRA8 為 34,799,360 位元組。空白、局部線稿和滿版圖的實際成本應分開測量。

1. 在[效能測試](../tests/benchmark.cl)加入相同尺寸的空白、局部線稿與滿版文件，分列內容圖塊數、圖塊資料容量、程序記憶體與筆觸延遲。保留目前的逐像素輸出作比對。
2. 空白層共用空白資料，首筆寫入才配置對應圖塊。編輯前保留舊圖塊供復原使用。先驗證畫線、擦除、遮罩和不足整塊的邊緣，再接上合成與檔案讀寫。
3. 在逐塊寫入期間模擬配置失敗。驗證原圖、作用中圖層、選區與復原分支不變。避免把所有記憶體壓力移到匯出時一次產生的全幅緩衝區。

### 圖塊穩定後可並行的工作

| 項目 | 驗收重點 |
|---|---|
| [#5 可設定的復原步數](https://github.com/jason920612/KritaCL/issues/5) → [#6 記憶體預算及磁碟交換](https://github.com/jason920612/KritaCL/issues/6) | 先通過 50 步混合操作、跨尺寸復原與分支切換，再測低預算換出、讀回、磁碟已滿及清理。 |
| [#4 動態圖層與群組](https://github.com/jason920612/KritaCL/issues/4) | 在小畫布驗證 13、32、100 層。穩定識別每個圖層，讓排序、遮罩、復原、專案和復原副本指向同一份內容。 |
| #3 後續尺寸 | 依序以 3508 × 4961、7680 × 4320 重跑四角及往返測試。逐項檢查列間距、位元組數、工具座標及檔案容量。 |
| #7 直接存回 | 依 #1、#4 擴充支援範圍。先核對節點與格式，遇到會遺失的資料提供另存或取消。經暫存檔重開驗證後才能替換原檔。 |

## P1　筆刷與圖層

| 工作 | 建議順序 |
|---|---|
| 筆刷 | [#8 預設及資源包](https://github.com/jason920612/KritaCL/issues/8) → [#9 手寫筆動態曲線](https://github.com/jason920612/KritaCL/issues/9) → [#10 仿製與專用筆刷](https://github.com/jason920612/KritaCL/issues/10)、[#11 自然及素描筆刷](https://github.com/jason920612/KritaCL/issues/11)、[#12 MyPaint 預設](https://github.com/jason920612/KritaCL/issues/12)。以相同筆路重播比較輸出。 |
| 遮罩 | #4 和 #7 穩定後加入 [#13 多重、群組及選取遮罩](https://github.com/jason920612/KritaCL/issues/13)，再做 [#14 變形與濾鏡遮罩](https://github.com/jason920612/KritaCL/issues/14)、[#15 線稿上色遮罩](https://github.com/jason920612/KritaCL/issues/15) 和 [#19 進階變形](https://github.com/jason920612/KritaCL/issues/19)。 |
| 圖層及精度 | [#16 複製連動、外部檔案及填充圖層](https://github.com/jason920612/KritaCL/issues/16) 需要新的圖層模型。[#17 混合、穿透群組及樣式](https://github.com/jason920612/KritaCL/issues/17) 要與 KRA 的合成結果比對。[#18 高色深直接繪製](https://github.com/jason920612/KritaCL/issues/18) 要同步驗證圖塊儲存和檔案往返。 |

## P2　完整創作流程

| 工作 | 關聯議題與前置條件 |
|---|---|
| 動畫 | [#20 各層獨立關鍵影格](https://github.com/jason920612/KritaCL/issues/20) 是 [#21 動畫曲線](https://github.com/jason920612/KritaCL/issues/21)、[#22 音訊與影片輸出](https://github.com/jason920612/KritaCL/issues/22) 和 [#23 分鏡](https://github.com/jason920612/KritaCL/issues/23) 的共同基礎。 |
| 物件與交換 | [#24 可編輯文字](https://github.com/jason920612/KritaCL/issues/24)、[#25 外部 SVG 與 KRA 向量](https://github.com/jason920612/KritaCL/issues/25) 需保留物件資料。[#33 分層 PSD](https://github.com/jason920612/KritaCL/issues/33) 另需混合模式、色深和匯出損失提示。 |
| 色彩與影像 | [#26 印刷色彩與軟打樣](https://github.com/jason920612/KritaCL/issues/26) 和 [#27 HDR 與顯示轉換](https://github.com/jason920612/KritaCL/issues/27) 依賴 #18。[#32 擴充濾鏡](https://github.com/jason920612/KritaCL/issues/32) 要能與 #14 一起預覽及儲存。 |
| 畫布工具 | [#28 輔助尺](https://github.com/jason920612/KritaCL/issues/28)、[#30 參考圖片](https://github.com/jason920612/KritaCL/issues/30) 和 [#31 進階選取](https://github.com/jason920612/KritaCL/issues/31) 可分開開發。[#29 無縫平鋪](https://github.com/jason920612/KritaCL/issues/29) 需要 #2 的跨邊界筆跡測試。 |
| 工作區與資源 | [#34 可搜尋的資源庫](https://github.com/jason920612/KritaCL/issues/34) 接續 #8。現有四組漸層收藏只涵蓋個人偏好。[#35 工作區與快捷鍵](https://github.com/jason920612/KritaCL/issues/35) 也會影響外掛與平板介面。 |

## P3　擴充與其他平台

- [#36 腳本介面](https://github.com/jason920612/KritaCL/issues/36)、[#37 外掛管理](https://github.com/jason920612/KritaCL/issues/37)、[#38 G’MIC-Qt](https://github.com/jason920612/KritaCL/issues/38) 需先界定外部執行環境、可用 API、權限和失敗後的復原方式。應用程式與平台介面維持以 Codelang 開發。
- [#39 Windows](https://github.com/jason920612/KritaCL/issues/39)、[#40 Linux](https://github.com/jason920612/KritaCL/issues/40) 先分離 AppKit、輸入和顯示介面，讓同一組繪圖與檔案測試能在不同平台執行。[#41 Android 平板](https://github.com/jason920612/KritaCL/issues/41) 另外依賴 #6 的記憶體管理與 #35 的彈性工作區。現有開發版以 Apple Silicon Mac 為目標。
