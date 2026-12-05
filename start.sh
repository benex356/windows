#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "錯誤：找不到 Docker CLI。請在支援 Docker 的 Codespace 環境執行。" >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "錯誤：Docker Compose plugin 不可用。" >&2
  exit 1
fi

mkdir -p windows windows2

avail_kb=$(df -Pk . | awk 'NR==2 {print $4}')
avail_gb=$((avail_kb / 1024 / 1024))
echo "目前專案檔案系統可用空間：約 ${avail_gb} GiB"
echo "提醒：64G + 32G 是虛擬磁碟的最大容量，不會一開始全數占用；下載安裝媒體及 Windows 安裝仍會消耗實際空間。"

if [ ! -f .env ]; then
  cp .env.example .env
  echo "已建立 .env。請先編輯 .env，設定 WIN_PASSWORD，再執行 ./start.sh。"
  exit 0
fi

if grep -q 'Replace-With-A-Long-Unique-Password' .env; then
  echo "錯誤：請先在 .env 將 WIN_PASSWORD 改成自己的密碼。" >&2
  exit 1
fi

docker compose config >/dev/null
docker compose up -d

echo
echo "Windows 容器已送出啟動指令。安裝過程可用以下命令查看："
echo "  docker compose logs -f windows"
echo "Codespaces 的 PORTS 分頁開啟 8006，即可查看 Windows 畫面。"
