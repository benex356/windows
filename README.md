# Ben Win11 zh-TW Codespaces starter

這個專案已經包含可用的 `compose.yml`。開啟專案後不必重新編寫 YAML。

## 內容

- `compose.yml`：預先設定 dockur/windows、Windows 11、繁體中文（台灣）、安裝媒體保留、兩顆虛擬硬碟。
- `windows/`：第一顆虛擬硬碟、Windows 安裝狀態及 dockur 下載的安裝來源。
- `windows2/`：第二顆由 dockur/QEMU 建立的虛擬硬碟。
- `.env.example`：密碼範本。
- `start.sh`：檢查環境並啟動 Compose。

## 第一次使用

1. 在 Codespaces 開啟這個專案。
2. 在 Terminal 執行：

   ```bash
   cp .env.example .env
   nano .env
   ```

3. 將 `WIN_PASSWORD` 改成自己的長密碼。
4. 執行：

   ```bash
   ./start.sh
   ```

5. 等待 Windows 安裝媒體下載及安裝完成。用：

   ```bash
   docker compose logs -f windows
   ```

   查看進度。Codespaces 的 **PORTS** 分頁開啟 8006 查看畫面。

## 繁體中文與 ISO/安裝來源

`LANGUAGE: "tw"` 是 dockur/windows 原始碼辨識的 Chinese (Traditional) 語言代碼；`REGION` 和 `KEYBOARD` 使用 `zh-TW`。

範本關閉 `MIDO`，因為 dockur 目前內建的 Windows 11 MIDO 直接 ISO 項目是英文版；啟用 `ESD` 語系下載路徑。`REMOVE: "N"` 要求安裝後保留下載的安裝來源。媒體由容器第一次啟動時自動取得，存放在 `windows/` 儲存資料夾；它不會在 ZIP/Git 專案原始碼內預先攜帶 Microsoft 的 Windows 二進位 ISO，也不保證下載檔名固定為 `Windows11.iso`。

## 磁碟與外接磁碟限制

- `DISK_SIZE` 和 `./windows:/storage`：第一顆虛擬磁碟。
- `DISK2_SIZE` 和 `./windows2:/storage2`：第二顆虛擬磁碟。
- Compose 沒有把 `/dev/sd*`、主機區塊裝置、USB 儲存裝置或其他既有 VHD/QCOW2 映像傳入 Windows。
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

**不要**在重啟或更新時刪除 `windows/` 或 `windows2/`，除非你確定要清除 Windows 虛擬機資料。

## 專案與授權

虛擬機容器來自 [dockur/windows](https://github.com/dockur/windows)。Windows 安裝媒體由使用者在執行時透過 dockur 的下載機制取得；本專案不重新散布 Windows ISO。請遵守 Microsoft Windows 授權條款。
