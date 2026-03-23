#!/bin/bash

# Script untuk menginstal semua dependensi sistem yang dibutuhkan (Ubuntu/Debian)
# Jalankan dengan: sudo ./bin/install_system_deps.sh

echo "== Memulai Instalasi Dependensi Sistem =="
echo "Versi Target: Ruby 3.3.8, MariaDB 11.8.x"

# 1. Update package list
echo "\n[1/5] Memperbarui daftar paket..."
sudo apt-get update

# 2. Instal Ruby dan alat pengembang
echo "\n[2/5] Menginstal Ruby dan alat build (gcc, make, dll)..."
sudo apt-get install -y ruby-full build-essential zlib1g-dev

# 3. Instal MariaDB/MySQL server dan development headers (untuk gem mysql2)
echo "\n[3/5] Menginstal MariaDB Server dsn Development Headers..."
sudo apt-get install -y mariadb-server libmariadb-dev libmariadb-dev-compat

# 4. Memastikan MariaDB berjalan & Berikan Akses Database
echo "\n[4/5] Mengatur Hak Akses Database (User: inventory_user)..." # sesuaikan user
sudo systemctl start mariadb
sudo systemctl enable mariadb

# Perintah untuk membuat user dan memberikan akses penuh
sudo mysql -e "CREATE USER IF NOT EXISTS 'inventory_user'@'localhost' IDENTIFIED BY '110705';" # sesuaikan user dan password
sudo mysql -e "GRANT ALL PRIVILEGES ON *.* TO 'inventory_user'@'localhost' WITH GRANT OPTION;" # sesuaikan user
sudo mysql -e "FLUSH PRIVILEGES;"

# 5. Instal Bundler (Global)
echo "\n[5/5] Menginstal Bundler..."
sudo gem install bundler

echo "\n== Instalasi Sistem Selesai! =="
echo "Langkah selanjutnya: Jalankan './bin/setup' untuk menyiapkan database dan aplikasi."
echo "Catatan: Jika MariaDB baru diinstal, Anda mungkin perlu mengatur user database secara manual."