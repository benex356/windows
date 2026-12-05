# Ben Win11 zh-TW Codespaces starter

本專案已預先設定為一鍵啟動 Windows 11。你不需要自行上傳 ISO、不需要建立 ESD、不需要手動編輯 `.env`。

## 啟動方式

在 GitHub Codespaces 的 Terminal 執行：

```bash
./start.sh
```

第一次執行時，腳本會自動：

1. 檢查 Docker 和 Docker Compose。
2. 建立安全的 Windows 登入密碼，儲存在本機被 Git 忽略的 `.env`。
3. 建立 Windows 虛擬磁碟資料夾。
4. 啟動 `dockur/windows` 容器。
5. 由容器向 Microsoft 取得 Windows 11 繁體中文（台灣）ISO，並開始安裝。

**安裝媒體採用 ISO-only 路徑：** `MIDO=Y`、`ESD=N`。不會使用 ESD 下載或建立 ESD 安裝映像。下載的 ISO 在安裝後會依 `REMOVE=Y` 設定清理，以節省 Codespaces 空間。

第二次以後再次執行 `./start.sh`，會沿用原本的密碼和虛擬機資料，不會重新產生密碼。

## 查看安裝畫面與進度

- 在 Codespaces 的 **PORTS** 分頁開啟連接埠 **8006**，查看 Windows 畫面。
- 查看容器安裝進度：

  ```bash
  docker compose logs -f windows
  ```

- Windows 帳號為 `Ben`。第一次執行時腳本會顯示自動產生的密碼，並保存在本機 `.env`；不要分享這個檔案或密碼。

## 預設設定

- 系統：Windows 11 x64
- 安裝媒體：Microsoft 官方 ISO 直接下載
- 語言：繁體中文（台灣），`LANGUAGE=tw`
- 地區：`zh-TW`
- 鍵盤：`zh-TW`
- 虛擬 CPU：2 核心
- 虛擬 RAM：4 GB
- 第一顆虛擬磁碟：64 GB，存放於 `windows/`
- 第二顆虛擬磁碟：32 GB，存放於 `windows2/`
- 網頁顯示：連接埠 8006
- RDP：連接埠 3389
- `KVM=N`：相容於沒有提供 `/dev/kvm` 的環境，但採軟體模擬時可能非常慢。

## 重要注意事項

- 第一次啟動需要網路，容器會從 Microsoft 下載數 GB 的 Windows 11 ISO；下載時間取決於網路與 Microsoft 服務狀態。
- Microsoft 可能限制自動化下載請求；若 Microsoft 拒絕 Codespaces 的下載連線，容器日誌會顯示下載失敗，這時自動流程無法繼續。
- Windows 虛擬機仍受 Codespaces 的磁碟、記憶體、CPU、執行時間及巢狀虛擬化限制。尤其 `KVM=N` 的軟體模擬速度可能很慢。
- 請使用符合 Microsoft 授權條款的 Windows 安裝媒體與授權。
- 不要刪除 `windows/` 或 `windows2/`，除非你確定要清除 Windows 虛擬機資料。

## 常用命令

```bash
./start.sh
docker compose logs -f windows
docker compose down
docker compose up -d
```

虛擬機容器來自 [dockur/windows](https://github.com/dockur/windows)。本專案不在 Git 儲存庫中散布 Windows 安裝媒體。
