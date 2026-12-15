#!/usr/bin/env bash
set -Eeuo pipefail

mkdir -p /run/php-fpm
php-fpm -D
exec /usr/sbin/httpd -D FOREGROUND
