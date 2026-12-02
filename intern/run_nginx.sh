#!/bin/sh
# Mục 4.1.2 – chạy trang tĩnh bằng image nginx có sẵn. Viết lệnh bên dưới.
# Script phải chạy được nhiều lần liên tiếp mà không lỗi.
set -eu

if docker container inspect nginx-tinh >/dev/null 2>&1; then
  docker rm -f nginx-tinh >/dev/null
fi

root_dir="$(cd "$(dirname "$0")/.." && pwd)"
site_path="${root_dir}/intern/site"
case "$(uname -s)" in
  MINGW*|MSYS*)
    site_path="$(cd "$root_dir" && pwd -W)/intern/site"
    ;;
esac

MSYS_NO_PATHCONV=1 docker run -d \
  --name nginx-tinh \
  --restart always \
  -p 8083:80 \
  --mount "type=bind,source=${site_path},target=/usr/share/nginx/html,readonly" \
  nginx:1.26-alpine
