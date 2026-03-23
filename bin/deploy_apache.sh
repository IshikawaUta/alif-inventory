#!/bin/bash

# Script Automasi Deployment Apache Reverse Proxy (Ubuntu/Debian)
# Jalankan dengan: sudo ./bin/deploy_apache.sh

APP_NAME="inventory-app"
APP_DIR=$(pwd)
DOMAIN="localhost" # Ganti dengan domain Anda jika ada
PORT=3000
USER=$(whoami)

echo "== Memulai Konfigurasi Deployment Apache =="

# 1. Pastikan Apache & PHP terinstal
echo "\n[1/5] Memeriksa Apache2 & PHP..."
sudo apt-get update
sudo apt-get install -y apache2 php php-mysql php-mbstring php-zip php-gd php-json php-curl

# 2. Instal phpMyAdmin (Non-interaktif)
echo "\n[2/5] Menginstal phpMyAdmin..."
echo "phpmyadmin phpmyadmin/dbconfig-install boolean true" | sudo debconf-set-selections
echo "phpmyadmin phpmyadmin/reconfigure-webconfig multiselect apache2" | sudo debconf-set-selections
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y phpmyadmin

# Aktifkan konfigurasi phpMyAdmin di Apache
if [ -f /etc/phpmyadmin/apache.conf ]; then
    sudo ln -sf /etc/phpmyadmin/apache.conf /etc/apache2/conf-available/phpmyadmin.conf
    sudo a2enconf phpmyadmin
fi

# 3. Aktifkan modul proxy Apache
echo "\n[3/5] Mengaktifkan modul Proxy Apache & PHP..."
sudo a2enmod proxy
sudo a2enmod proxy_http
sudo systemctl restart apache2

# 3. Buat Konfigurasi VirtualHost Apache
echo "\n[3/5] Membuat konfigurasi VirtualHost..."
VHOST_CONF="/etc/apache2/sites-available/$APP_NAME.conf"
sudo bash -c "cat > $VHOST_CONF <<EOF
<VirtualHost *:80>
    ServerName $DOMAIN
    
    ProxyPass /phpmyadmin !
    ProxyPass /phpmyadmin/ !

    ProxyPreserveHost On
    ProxyPass / http://127.0.0.1:$PORT/
    ProxyPassReverse / http://127.0.0.1:$PORT/

    ErrorLog \${APACHE_LOG_DIR}/$APP_NAME-error.log
    CustomLog \${APACHE_LOG_DIR}/$APP_NAME-access.log combined
</VirtualHost>
EOF"

sudo a2ensite $APP_NAME.conf
sudo a2dissite 000-default.conf # Nonaktifkan default jika di localhost
sudo systemctl reload apache2

# 4. Buat Systemd Service untuk Aplikasi
echo "\n[4/5] Membuat Systemd Service..."
SERVICE_FILE="/etc/systemd/system/$APP_NAME.service"
sudo bash -c "cat > $SERVICE_FILE <<EOF
[Unit]
Description=Ruby Inventory Management App
After=network.target mysql.service

[Service]
Type=simple
User=$USER
WorkingDirectory=$APP_DIR
ExecStart=/usr/local/bin/bundle exec eksa-server
Restart=always
Environment=PATH=/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
Environment=BUNDLE_GEMFILE=$APP_DIR/Gemfile

[Install]
WantedBy=multi-user.target
EOF"

# 5. Aktifkan Service
echo "\n[5/5] Mengaktifkan dan menjalankan service aplikasi..."
sudo systemctl daemon-reload
sudo systemctl enable $APP_NAME
sudo systemctl start $APP_NAME

echo "\n== Deployment Berhasil! =="
echo "Aplikasi sekarang berjalan di latar belakang (Systemd)."
echo "Anda dapat mengaksesnya melalui: http://$DOMAIN"
echo "\nPerintah berguna:"
echo "  - Cek Status: sudo systemctl status $APP_NAME"
echo "  - Cek Log: sudo journalctl -u $APP_NAME -f"
echo "  - Restart: sudo systemctl restart $APP_NAME"
