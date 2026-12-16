#!/bin/sh
set -e

PORT="${PORT:-80}"
API_BASE_URL="${API_BASE_URL:-http://127.0.0.1:8000/api/v1}"

printf '{"apiBaseUrl":"%s"}\n' "$API_BASE_URL" > /usr/share/nginx/html/config.json
sed -i "s/listen 80;/listen ${PORT};/" /etc/nginx/conf.d/default.conf

exec nginx -g "daemon off;"
