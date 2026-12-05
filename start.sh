#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

# Check Docker before preparing local settings.
if ! command -v docker >/dev/null 2>&1; then
  echo "錯誤：找不到 Docker CLI。請在支援 Docker 的 GitHub Codespaces 環境執行。" >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "錯誤：Docker Compose plugin 不可用。" >&2
  exit 1
fi

# Create a strong local Windows password automatically. Keep it outside Git.
current_password=""
if [[ -f .env ]]; then
  current_password="$(sed -n 's/^WIN_PASSWORD=//p' .env | tail -n 1)"
fi

if [[ -z "$current_password" || "$current_password" == "ChangeThisPassword-Please" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    new_password="$(openssl rand -hex 24)"
  else
    new_password="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
  fi

  if [[ -f .env ]]; then
    sed -i '/^WIN_PASSWORD=/d' .env
  else
    : > .env
  fi

  (
    umask 077
    printf 'WIN_PASSWORD=%s\n' "$new_password" >> .env
  )
  chmod 600 .env
  current_password="$new_password"

  echo "已自動建立 Windows 登入密碼，並安全儲存在本機 .env："
  echo "  使用者：Ben"
  echo "  密碼：$current_password"
  echo "請自行保存密碼；.env 已加入 .gitignore，不會提交到 Git。"
else
  chmod 600 .env
  echo "已沿用本機 .env 中既有的 Windows 登入密碼。"
fi

mkdir -p windows windows2

avail_kb="$(df -Pk . | awk 'NR==2 {print $4}')"
avail_gb=$((avail_kb / 1024 / 1024))

echo
echo "Windows 11 安裝設定："
echo "  版本：Windows 11 x64"
echo "  語言：繁體中文（台灣）"
echo "  安裝媒體：Microsoft 官方 ISO"
echo "  ESD：停用"
echo "  可用磁碟空間：約 ${avail_gb} GiB"

if (( avail_gb < 25 )); then
  echo "警告：可用空間偏低。下載 ISO 和建立 Windows 虛擬磁碟可能需要更多空間。" >&2
fi

echo
echo "正在檢查 Compose 設定並啟動 Windows 容器..."
docker compose config >/dev/null
docker compose up -d

echo
echo "容器已啟動。首次啟動會自動向 Microsoft 取得 Windows 11 ISO（不使用 ESD），並開始安裝。"
echo "安裝進度：docker compose logs -f windows"
echo "Windows 畫面：在 Codespaces 的 PORTS 分頁開啟 8006。"
