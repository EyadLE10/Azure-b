#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mountpoint -q /mnt/wheel-data
test -f /mnt/wheel-data/.wheel-volume
findmnt --mountpoint /mnt/wheel-data
docker compose up -d --build --wait --wait-timeout 90
docker compose ps
curl -fsS http://localhost/health
test -s /mnt/wheel-data/wheel.db