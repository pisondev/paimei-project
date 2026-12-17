#!/bin/bash
# Dijalankan di server (vps-jagoan) dari ~/projects/paimei: ssh -t vps-jagoan 'cd ~/projects/paimei && ./deploy.sh'
set -euo pipefail
cd "$(dirname "$0")"
echo "🚀 Memulai Update Project Paimei..."

# Cukup pull satu kali di root folder (projects/paimei)
git pull origin main

# Rebuild dan jalankan container
echo "📦 Membangun ulang container..."
docker compose up -d --build

# Migrasi lewat jaringan Docker compose (port DB tidak dibuka ke host).
# Password diambil dari .env yang gitignored, tidak pernah ditulis di berkas ini.
echo "⏳ Mengecek dan Menjalankan Migrasi Database..."
POSTGRES_PASSWORD=$(grep '^POSTGRES_PASSWORD=' .env | cut -d= -f2-)
docker run --rm --network paimei_default \
  -v "$PWD/paimei-api/internal/core/db/migrations:/migrations:ro" \
  migrate/migrate -path=/migrations/ \
  -database "postgres://user_paimei:${POSTGRES_PASSWORD}@paimei-db:5432/paimei_db?sslmode=disable" up

# Bersihkan image lama
docker image prune -f
echo "✅ Paimei Berhasil Diperbarui dan Siap Beroperasi!"
