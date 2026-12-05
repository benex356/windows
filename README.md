# Ben Win11 zh-TW Codespaces starter

這個專案直接使用你提供的 Windows 11 ISO 安裝，不再走 ESD 下載或 ESD 映像建立流程。

## 內容

- `compose.yml`：預先設定 dockur/windows、繁體中文（台灣）地區與鍵盤、唯讀 ISO 掛載、兩顆虛擬硬碟。
- `Windows11.iso`：由使用者自行放入專案根目錄的 Windows 11 安裝 ISO；不會提交到 Git。
- `windows/`：第一顆虛擬硬碟與 Windows 安裝狀態。
- `windows2/`：第二顆由 dockur/QEMU 建立的虛擬硬碟。
- `.env.example`：密碼設定範本。
- `start.sh`：檢查 ISO、Docker 與 Compose 後啟動服務。

## 第一次使用

1. 在 GitHub Codespaces 開啟這個專案。
2. 將你有權使用的 **Windows 11 x64 ISO** 上傳到專案根目錄，檔名設為：

   ```text
   Windows11.iso
   ```

   建議使用繁體中文（台灣）版本的 ISO，以配合本專案的 zh-TW 無人值守安裝設定。ISO 不要提交到 Git 儲存庫；`.gitignore` 已排除這個檔案。
3. 設定登入密碼：

   ```bash
   cp .env.example .env
   nano .env
   ```

   將 `WIN_PASSWORD` 改成自己的長密碼。
4. 啟動：

   ```bash
   ./start.sh
   ```

5. 查看安裝進度：

   ```bash
   docker compose logs -f windows
   ```

   Codespaces 的 **PORTS** 分頁開啟 8006，即可查看 Windows 畫面。

## ISO 安裝方式

- 容器將專案根目錄的 `Windows11.iso` 以唯讀方式掛載到 `/custom.iso`。
- 這是 dockur/windows 官方支援的自訂 ISO 用法；不需要設定 `ESD` 或 `MIDO`，也不需要產生 `.esd` 檔。
- 專案不會附帶或重新散布 Windows ISO。請自行提供合法、可開機的 Windows 11 x64 ISO，並遵守 Microsoft Windows 授權條款。
- 若沒有 `Windows11.iso` 或檔案為空，`./start.sh` 會停止並顯示提示，不會啟動容器。
- `LANGUAGE: "tw"`、`REGION: "zh-TW"` 和 `KEYBOARD: "zh-TW"` 用於無人值守安裝的繁體中文（台灣）語言／地區／鍵盤設定。請使用相符的繁體中文 ISO。

## 磁碟與外接磁碟限制

- `DISK_SIZE` 和 `./windows:/storage`：第一顆虛擬磁碟。
- `DISK2_SIZE` 和 `./windows2:/storage2`：第二顆虛擬磁碟。
- Compose 沒有把主機區塊裝置、USB 儲存裝置或其他既有 VHD/QCOW2 映像傳入 Windows。
- `windows` 與 `windows2` 是 Codespaces 專案工作目錄內的資料夾；QEMU 在其中建立虛擬磁碟檔，不是把另一顆實體硬碟直通給 Windows。

## Codespaces 限制

`KVM: "N"` 避免在沒有 `/dev/kvm` 的 Codespaces 環境因裝置不存在而直接失敗，但代表 QEMU 使用軟體模擬，效能可能非常慢。若環境確實提供 KVM，需自行確認權限後再切換 `KVM` 並傳入 `/dev/kvm`。此範本不保證每種 Codespaces 機器規格都能順利執行 Windows 11；記憶體、磁碟配額、巢狀虛擬化與平台政策仍會限制執行。

## 常用命令

```bash
docker compose config
docker compose up -d
docker compose logs -f windows
docker compose down
```

**不要**在重啟或更新時刪除 `Windows11.iso`、`windows/` 或 `windows2/`，除非你確定要移除安裝來源或清除 Windows 虛擬機資料。

## 專案與授權

虛擬機容器來自 [dockur/windows](https://github.com/dockur/windows)。本專案只掛載使用者自行提供的 Windows ISO，不包含 Windows 二進位安裝媒體。請遵守 Microsoft Windows 授權條款。
