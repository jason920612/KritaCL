# KritaCL

KritaCL 是獨立開發的 Codelang 數位繪圖軟體，長期目標是重寫 Krita 的繪圖工作流程。專案與 KDE / Krita 官方無隸屬關係。目前的開發版以 Apple Silicon Mac 為主。

## 建置

需有 Apple Silicon Mac、macOS 13 以上與 Command Line Tools。已在 macOS 27.2 實測。從儲存庫根目錄執行下列指令。

```sh
make
make check
make smoke
make run
```

首次建置會從 [Codelang](https://github.com/jason920612/codelang/tree/6478cca3404a642930e7876abbbb7800cb53cd34) 下載固定版本的編譯器原始碼及 1.245.1 Mac 種子，逐一比對摘要，套用本專案的 Darwin 擴充並檢查兩代自舉結果。若現有 Codelang 工作區有指定提交及對應的 `build/clself`，可以執行 `make CL_ROOT=../cl` 離線建置，過程只會讀取該目錄。成品是 `build/KritaCL.app`，使用本機 ad hoc 簽章，尚未經 Apple 公證。

## 操作

- 在 1200 × 800 的 sRGB 畫布上拖曳即可繪畫。右側可以選擇顏色和筆刷預設，上方調整筆徑和不透明度。
- B 切換圓筆，E 切換橡皮擦，I 取色，方括號調整筆徑。
- 按住空白鍵拖曳或按 H 平移。滾動縮放，0 符合視窗，1 顯示原尺寸。
- ⌘Z 復原，⇧⌘Z 重做。保留最近 12 步，包含圖層變更。Tab 隱藏面板，Esc 恢復。
- V 切換筆跡平滑。X 交換前後景色，D 重設黑白。繪圖板壓力會調整筆徑，已驗證模擬壓力序列，實體筆尚待測試。
- 右側可新增、刪除、選取、排序與隱藏圖層，並設定不透明度、Alpha 鎖定與混合模式。支援最多四個透明繪圖層，底下是白紙。
- 在畫布按右鍵呼叫環形調色盤。R 拖出矩形選取，⌘A 全選，⌘D 取消選取，Delete 清除。F 填滿連通的同色區域，G 拖曳前景到背景的漸層。編輯選單可水平或垂直翻轉。
- ⌘N 新增空白畫布，⇧⌘O 開啟 ORA。變更文件前如有尚未儲存的筆觸會要求確認。
- ⌘O 匯入 PNG 或 JPEG，等比例置中並填白，取代目前圖層，可復原。
- ⌘S 儲存 OpenRaster 分層檔。⌥⌘S 與 ⇧⌘S 分別匯出合併的 PNG 與 JPEG。匯出平面影像後仍會保留未存檔提示。

### 目前的格式範圍

OpenRaster 支援 1200 × 800 的平面圖層堆疊，圖層須在畫布內，混合模式可用正常、色彩增值、濾色、覆蓋、變暗與變亮。透明度以整數百分比保存。重開檔案時會重新編號。Alpha 鎖定與白紙標記為 KritaCL 擴充，其他編輯器可能忽略這些標記。讀取限制為 ZIP32 的 STORE 或 DEFLATE，最多 32 項、每項 8 MiB、總計 64 MiB，UTF-8 的 stack.xml 上限 32 KiB。

畫布尺寸固定，尚未支援 KRA、動畫或其他作業系統。

## 架構與驗證

應用程式、自繪控制項和編譯器擴充皆以 Codelang 撰寫。Makefile 負責下載、編譯、簽章及測試。Mac 後端在明確選用的原始程序中產生 arm64 呼叫指令並綁定 libSystem。AppKit 管理視窗及事件，Core Graphics 繪製控制項，Core Image 透過 Metal 變換、裁切及合成畫布。像素筆刷在 CPU 運算。

`make check` 嚴格驗證 `src/paint_math.cl` 的函數契約，再執行記憶體介面、回呼、筆觸、圖層、歷史、控制項重播和影像格式測試。`make smoke` 會短暫開啟真實視窗並驗證 Metal 命令完成，需要圖形登入工作階段。原始指標、系統呼叫、互動迴圈和部分繪圖程序使用 `unverified proc`，依賴有檢查，實作未全部形式化證明。
