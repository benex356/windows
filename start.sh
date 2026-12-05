#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

ISO_FILE="$PWD/Windows11.iso"

if [[ ! -f "$ISO_FILE" || ! -s "$ISO_FILE" ]]; then
  echo "錯誤：找不到 Windows 11 ISO 檔案：$ISO_FILE" >&2
  echo "請先將合法且可開機的 Windows 11 x64 .iso 上傳到專案根目錄，並命名為 Windows11.iso。" >&2
  echo "本專案直接掛載 ISO，不會下載或建立 ESD 安裝映像。" >&2
  exit 2
fi

if [[ ! -r "$ISO_FILE" ]]; then
  echo "錯誤：目前帳號無法讀取 $ISO_FILE" >&2
  exit 2
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "錯誤：找不到 Docker CLI。請在支援 Docker 的 Codespace 環境執行。" >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "錯誤：Docker Compose plugin 不可用。" >&2
  exit 1
fi

mkdir -p windows windows2

iso_size=$(du -h "$ISO_FILE" | awk '{print $1}')
avail_kb=$(df -Pk . | awk 'NR==2 {print $4}')
avail_gb=$((avail_kb / 1024 / 1024))
echo "使用本機 Windows 11 ISO：$ISO_FILE（$iso_size）"
echo "目前專案檔案系統可用空間：約 ${avail_gb} GiB"
echo "提醒：64G + 32G 是虛擬磁碟的最大容量，不會一開始全數占用；Windows 安裝仍會消耗實際空間。"

docker compose config >/dev/null
docker compose up -d

echo
echo "Windows 容器已送出啟動指令。安裝過程可用以下命令查看："
echo "  docker compose logs -f windows"
echo "Codespaces 的 PORTS 分頁開啟 8006，即可查看 Windows 畫面。"
