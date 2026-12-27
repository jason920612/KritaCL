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
- ⌘Z 復原，⇧⌘Z 重做。保留最近 12 步。⌘S 儲存完整畫布 PNG。

目前僅有一個固定尺寸的點陣圖層。尚未支援 KRA、筆壓、動畫或其他作業系統。

## 架構與驗證

應用程式、自繪控制項和編譯器擴充皆以 Codelang 撰寫。Makefile 負責下載、編譯、簽章及測試。Mac 後端在明確選用的原始程序中產生 arm64 呼叫指令並綁定 libSystem。AppKit 管理視窗及事件，Core Graphics 繪製控制項，Core Image 透過 Metal 變換、裁切及合成畫布。像素筆刷在 CPU 運算。

`make check` 嚴格驗證 `src/paint_math.cl` 的函數契約，再執行記憶體介面、筆觸、歷史及控制項重播測試。`make smoke` 會短暫開啟真實視窗並驗證 Metal 命令完成，需要圖形登入工作階段。原始指標、系統呼叫、互動迴圈和部分繪圖程序使用 `unverified proc`，依賴有檢查，實作未全部形式化證明。
