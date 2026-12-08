#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
# скрипт не завершаем, чтобы проверить не отходя от кассы
psql -h raspi -U postgres -v ON_ERROR_STOP=1 -f 00_all.sql -f -
