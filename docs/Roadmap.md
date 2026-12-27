# KritaCL 開發路線圖

這份整理對應 v0.45.0 和 [GitHub 議題](https://github.com/jason920612/KritaCL/issues) #1–#41。優先級沿用議題標題。下列順序依技術相依關係安排，進度以可重現的測試為準。

## 已能驗收的部分

| 需求 | v0.45.0 可重現的結果 | 仍有的限制 |
|---|---|---|
| [#1 A4 插畫往返](https://github.com/jason920612/KritaCL/issues/1) | [直式與橫式 A4 測試](../tests/a4_interop.cl)經原版 Krita 重存兩次，保留 300 ppi、兩層及一張透明度遮罩。[開檔失敗測試](../tests/a4_kra.cl)保護目前作品、選區和復原紀錄。 | 僅驗收指定的 sRGB RGBA8 工作流程。 |
| [#2 按需配置圖塊](https://github.com/jason920612/KritaCL/issues/2) | [A4 實測](Tiles.md)涵蓋空白、局部筆跡與滿版。27 個檢查點逐位元組比對舊版。中途配置失敗後可復原、重做及重試。 | 合成圖、遮罩、編輯及解碼暫存仍會使用連續緩衝區。 |
| [#3 大型畫布](https://github.com/jason920612/KritaCL/issues/3) | [4K、A3、8K 實測](LargeCanvas.md)涵蓋四角筆跡、魔棒、遮罩、旋轉、裁切、縮放、復原及 ORA、PNG 重開。另驗證 8K 原生畫面顯示和處理暫存空間不足。 | 每邊 7680 像素、總計 33,177,600 像素。各格式另有容量限制。 |
| [#4 動態圖層與群組](https://github.com/jason920612/KritaCL/issues/4) | [13、32、100 層測試](Layers.md)涵蓋巢狀群組、濾鏡、遮罩、排序、複製、合併與刪除後復原。完整 ORA 及自動復原副本均能重開。 | 群組深度最多 128 層。分層 KRA 和 PSD 各限 12 個繪圖層及 12 個群組。 |
| [#5 復原步數與預算](https://github.com/jason920612/KritaCL/issues/5) | [50 步混合編輯及 100 步循環測試](../tests/history_mixed.cl)逐步核對原圖、遮罩、選區、作用中圖層及儲存狀態。可在「編輯 → 復原紀錄…」預覽與調整兩項上限。 | 最多 100 步。選區與向量另有獨立歷史。[用量計算與限制](History.md)。 |
| [#6 記憶體預算及磁碟交換](https://github.com/jason920612/KritaCL/issues/6) | [三種預算逐位元組比對](Swap.md)並測試磁碟額度用盡、不可寫入、短讀、損壞資料、換目錄與開檔失敗。關閉文件後釋放交換檔，能重開獨立的自動復原副本。 | 預設關閉。目標只涵蓋繪圖圖塊，工作區、遮罩、合成與解碼用量另計。 |
| [#7 KRA 續編](https://github.com/jason920612/KritaCL/issues/7) | [雙向相容表](KRA.md)和[存回測試](../tests/save.cl)涵蓋能完整重建的自產 KRA、暫存驗證、變更偵測及另外儲存 ORA 的提示。 | 原版 Krita 建立或重存的 KRA 仍須匯出新副本。 |
| [#8 筆刷與資源包](https://github.com/jason920612/KritaCL/issues/8) | [筆刷對照](KritaBrushes.md)涵蓋 KPP 2.2、5.0、共用筆尖與材質、筆壓、預覽、重載及錯誤保護。 | 只支援部分像素筆刷。完整筆跡、材質和其他引擎仍需核對。 |
| [#9 筆刷動態](https://github.com/jason920612/KritaCL/issues/9) | [試畫與驗證](BrushDynamics.md)涵蓋六種輸入、四個輸出、曲線編輯、個別儲存，以及輕壓、折返和抬筆重播。 | 尚無實體繪圖板的型號、驅動程式與試畫紀錄。 |
| [#10 專用筆刷](https://github.com/jason920612/KritaCL/issues/10) | [五種操作與試畫](SpecialtyBrushes.md)涵蓋跨圖層仿製、推移、放大、模糊和法線。測試選區、半透明像素及整筆復原。 | 仿製使用固定快照。濾鏡限模糊，法線使用手動角度或筆尖角度曲線。尚待原版同路徑輸出比對。 |
| [#11 自然與幾何筆刷](https://github.com/jason920612/KritaCL/issues/11) | [八種筆刷與原版參數對照](NaturalBrushes.md)涵蓋 24 個控制項、短點、長弧、交叉線及四向鏡射。同一條折線分段送入後，逐像素結果一致。 | 自製演算法。尚未支援這些引擎的原版預設轉換，仍要比對實體繪圖板與原版輸出。 |
| [#12 MyPaint](https://github.com/jason920612/KritaCL/issues/12) | [兩支自製 .myb](MyPaint.md)含預覽、參數與略過項目。與原版 Krita 5.3.5 繪圖圖層[重播對照](MyPaintReference.md)，八組乾筆的線寬與末端位置均吻合。已驗證切換、重載和復原。 | 限 v3、20 種設定及三種輸入。筆壓和速度為固定事件，尚未涵蓋全部預設及硬體。 |
| [#13 多重、群組及選取遮罩](https://github.com/jason920612/KritaCL/issues/13) | [九層燈塔範例](Masks.md)可調整圖層、群組遮罩和命名選區，支援編輯、排序、復原、ORA 與 KRA 重開。[原版重存](MaskReference.md)後九層原圖及四張遮罩逐位元組一致。 | 每個清單最多 256 張。分層 KRA 合計 256 張。其他 ORA 讀取器可能略過遮罩，分層 PSD 不接受進階遮罩。 |
| [#14 變形與濾鏡遮罩](https://github.com/jason920612/KritaCL/issues/14) | [六層明信片範例](EffectMasks.md)可改透視、繪製調色範圍、切換順序、停用效果及復原。完整 ORA 重開後保留原稿和設定。 | 每個繪圖層可啟用一張變形遮罩。尚無原生 KRA 或 PSD 效果遮罩。 |
| [#15 上色遮罩](https://github.com/jason920612/KritaCL/issues/15) | [彗星信差](ColorizeMasks.md)可指定線稿、畫色彩和透明提示、補小缺口、預覽及單筆換色。已驗證取消、重算、轉出繪圖層、復原和完整 ORA 重開。 | 每個繪圖層一張。修改線稿後須手動更新。轉出底色不含後續效果，白紙可能重新顯示。分層 KRA、PSD 尚不支援。 |
| [#16 連動、外部檔案及填充圖層](https://github.com/jason920612/KritaCL/issues/16) | [風中的鯉魚旗](SourceLayers.md)可試連動位移、獨立遮罩、重新指定及三種填充。已驗證來源遺失、復原、畫布變更和 ORA 重開。 | 完整 ORA 保留設定。外部檔案支援單張 PNG、JPEG，重開須手動重新指定才能更新。尚無原生 KRA 或 PSD 對應。 |

執行 `make check` 可跑畫布及檔案測試。已安裝原版 Krita 的 Mac 另執行 `make interop`。用 `make example` 建立兩層的 `build/aurora-300ppi.kra`，可自行試畫後回到 Krita 檢查遮罩。

## P0　先讓大型文件能穩定編輯

### 圖塊儲存與後續工作

[繪圖層](../src/tiles.cl)與[畫布歷史](../src/canvas_history.cl)已按需保留 64 × 64 圖塊。從「影像 → 記憶體用量」可查看圖塊及程序用量。繪圖歷史已能單獨設定容量。後續擴充圖層數與畫布時仍須追蹤暫存緩衝區和工作圖層的峰值，持續檢查低預算下的像素一致性。

### P0 驗收順序與相依項目

| 項目 | 驗收重點 |
|---|---|
| #7 後續相容性 | 逐項保留外部 KRA 的原生節點、畫布外像素和附加資料，擴大可安全存回的檔案範圍。各新功能均須附上原版 Krita 重開結果。 |

## P1　筆刷與圖層

| 工作 | 建議順序 |
|---|---|
| 筆刷 | [#8 預設及資源包](https://github.com/jason920612/KritaCL/issues/8) → [#9 手寫筆動態曲線](https://github.com/jason920612/KritaCL/issues/9) → [#10 仿製與專用筆刷](https://github.com/jason920612/KritaCL/issues/10)、[#11 自然及素描筆刷](https://github.com/jason920612/KritaCL/issues/11)、[#12 MyPaint 預設](https://github.com/jason920612/KritaCL/issues/12)。已有三支可重播的原創預設和四組動態曲線範例。已有五種專用模式和八種自然與幾何筆刷。MyPaint 已支援 v3 預設與同名預覽，實體繪圖板試畫及其餘動態輸入仍待補足。 |
| 遮罩 | 已用[原版灰階量測](MaskReference.md)、[明信片](EffectMasks.md)與[彗星信差](ColorizeMasks.md)驗證 #13、#14、#15。接續 [#19 進階變形](https://github.com/jason920612/KritaCL/issues/19)。 |
| 圖層及精度 | [#16 複製連動、外部檔案及填充圖層](https://github.com/jason920612/KritaCL/issues/16) 已可用[八層範例](SourceLayers.md)驗證。[#17 混合、穿透群組及樣式](https://github.com/jason920612/KritaCL/issues/17) 要與 KRA 的合成結果比對。[#18 高色深直接繪製](https://github.com/jason920612/KritaCL/issues/18) 要同步驗證圖塊儲存和檔案往返。 |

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
