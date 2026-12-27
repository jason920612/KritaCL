# MyPaint 筆刷庫

![Reeds 輕壓與重壓、慢速與快速筆跡，右側為 ReedsWet 在彩色筆跡上混色](myb.png)

## 畫出兩種不同的筆觸

1. 新增繪圖層，開啟「筆刷 → MyPaint 筆刷庫…」。選 **Reeds**，按「使用筆刷」。先慢慢畫一條弧線，再快速重畫。保持速度不變時，筆壓越重，筆跡越寬、越深。
2. 在同一圖層鋪一塊紅色和一塊白色，把前景改成藍色。選 **ReedsWet**，從紅色區域一路畫到白色區域。觀察筆尖夾帶的紅色逐漸退去。抬筆後再從白色處起筆，兩筆的顏色不會互相傳遞。
3. 按 ⌘Z 復原整筆。切換筆刷或開啟另一份文件時，前一筆的顏料、取樣位置和速度會一起清除。

兩支範例已隨 App 提供，也可直接下載 [Reeds-MyPaint.zip](https://github.com/jason920612/KritaCL/releases/download/v0.42.0/Reeds-MyPaint.zip)。要單獨取得檔案，可下載[乾筆](../examples/myb/Reeds.myb)及其[預覽圖](../examples/myb/Reeds_prev.png)，或[濕筆](../examples/myb/ReedsWet.myb)及其[預覽圖](../examples/myb/ReedsWet_prev.png)。執行 `make package-myb` 會把這四個檔案打包為 `build/Reeds-MyPaint.zip`。

## 匯入自己的筆刷

選「匯入 .myb…」並打開 MyPaint 第 3 版 JSON 預設。若有預覽圖，讓兩個檔案留在同一資料夾，例如 `Ink.myb` 和 `Ink_prev.png`。左側是檔案附的預覽，右側用目前版本的引擎按固定路徑、壓力和時間試畫。色帶用來觀察拾色，試畫不會改動畫布或復原記錄。

面板左下列出檔案內可用的參數、基準值和輸入曲線。右下列出未支援的設定與輸入，例如 `anti_aliasing` 或 `random`。有略過項目時，面板上方會顯示橙色提示。未指定的設定採用預設值。同名預設內容相同時重用原項目，內容不同時會要求改名，避免覆寫。

匯入完成就會寫入筆刷庫。「使用筆刷」套用目前選項，保留前景色，將工具不透明度設為 100%，筆刷本身仍有獨立不透明度。「取消」保留已匯入項目，不改用正在瀏覽的筆刷。「移除…」只刪除庫中的副本。內建範例不提供移除操作。

## 參數與限制

輸入曲線可來自筆壓 `pressure`、短時間速度 `speed1`、長時間速度 `speed2`。每個輸入以折線取樣，結果加到基準值。MyPaint 的半徑使用自然對數，像 `2.772589` 對應約 16 px。參數概念可參考 [Krita 的 MyPaint 引擎說明](https://docs.krita.org/en/reference_manual/brushes/brush_engines/mypaint_engine.html)及 [libmypaint 筆刷設定](https://github.com/mypaint/libmypaint/blob/v1.6.1/brushsettings.json)。

| 功能 | 可用的設定 |
|---|---|
| 筆尖與形狀 | `radius_logarithmic`、`hardness`、`elliptical_dab_ratio`、`elliptical_dab_angle` |
| 顏料與透明度 | `opaque`、`opaque_multiply`、`opaque_linearize`、`eraser`、`lock_alpha` |
| 筆印密度與起筆 | `dabs_per_actual_radius`、`dabs_per_basic_radius`、`dabs_per_second`、`stroke_threshold` |
| 混色 | `smudge`、`smudge_length`、`smudge_radius_log` |
| 速度 | `speed1_slowness`、`speed2_slowness`、`speed1_gamma`、`speed2_gamma` |

- **相容範圍**　目前以 Codelang 自行實作上述設定。使用目前的前景色。紙紋、隨機抖動、傾斜輸入、光譜混色及其他未列設定尚未重現。未提供舊版純文字格式、匯出 .myb 或轉換 MyPaint 引擎 .kpp。
- **筆尖大小**　工具可設半徑 1–100 px，壓力調整後的半徑上限為 100 px。橢圓長寬比限制在 1–10。沿路徑每像素最多四個筆印，另支援定時落墨。極密集筆刷的試畫及拖動可能較慢。
- **檔案與保存**　每支預設最多 1 MiB，最多 256 個設定，每個設定最多 32 條輸入，每條 2–64 個節點。選用的預覽限 2 MiB、1024 × 1024 以內的靜態 PNG，無法讀取時會略過圖片。最多保存 256 支匯入筆刷，庫上限 32 MiB，位於 `~/Library/Application Support/KritaCL/MyPaint-v1.plist`。原始檔移動後仍能重載。遇到損壞的庫會停止寫入。

## 驗證

[與原版 Krita 比較的數據和測試方法](MyPaintReference.md)列出兩個範例的固定事件與取樣值。執行 `make compare-myb` 重播 KritaCL 的筆跡，對照已記錄的原版圖層讀值。驗收要求線寬和尾端位置相同，取樣 Alpha 與 RGB 各色頻差不超過 4。這項命令不會啟動原版 Krita。

`make check` 另測損壞或過大的檔案、筆刷庫重開、預覽隔離、切換筆刷和文件、極細筆尖、選區、鏡射、透明度鎖定、復原與重做。執行 `make example-myb` 可重畫上方的比較圖及兩張預覽。實體繪圖板和驅動程式仍需另外試畫。
