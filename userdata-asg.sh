#!/bin/bash
set -e

# --------------------------
# Read variables from Terraform
# --------------------------
RAW_ENDPOINT="${rds_endpoint}"
DBHost=$(echo "$RAW_ENDPOINT" | sed 's/:3306//')
DBUser="${db_username1}"
DBPass="${db_password1}"
DBName="${db_name1}"

# --------------------------
# Get current EC2 Public IP
# --------------------------
#PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)
#SITE_URL="http://$PUBLIC_IP"
SITE_URL="http://${alb_dns_name}"

# --------------------------
# Install packages
# --------------------------
dnf update -y
dnf install httpd mariadb105-server.x86_64 zip unzip wget php php-mysqlnd php-fpm php-json php-mbstring php-xml php-gd -y

# --------------------------
# Download WordPress backup
# --------------------------
BACKUP_URL="https://wpbucket-capstone.s3.us-west-2.amazonaws.com/final-site.zip"

wget $BACKUP_URL -O /tmp/final.zip
unzip /tmp/final.zip -d /tmp/site/
cp -R /tmp/site/* /var/www/html/

# --------------------------
# Start services
# --------------------------
systemctl enable --now httpd
systemctl start httpd

chown -R apache:apache /var/www/html/
chmod -R 755 /var/www/html/

# --------------------------
# Import MySQL Backup
# --------------------------
if [ -f "/tmp/site/backup.sql" ]; then
    mysql -h $DBHost -u $DBUser -p$DBPass $DBName < /tmp/site/backup.sql
else
    echo "Database import file NOT FOUND" >> /var/log/userdata-error.txt
fi

# --------------------------
# Install WP-CLI
# --------------------------
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp

# --------------------------
# Update wp-config.php
# --------------------------
sed -i "s/'database_name_here'/'$DBName'/g" /var/www/html/wp-config.php
sed -i "s/'username_here'/'$DBUser'/g" /var/www/html/wp-config.php
sed -i "s/'password_here'/'$DBPass'/g" /var/www/html/wp-config.php
sed -i "s/'localhost'/'$DBHost'/g" /var/www/html/wp-config.php

# --------------------------
# Fix WordPress Site URL
# --------------------------
mysql -h $DBHost -u $DBUser -p$DBPass $DBName -e "
UPDATE wp_options
SET option_value='$SITE_URL'
WHERE option_name IN ('siteurl','home');
"

# --------------------------
# Replace old IP inside all content (posts, pages, menus, Elementor, etc.)
# --------------------------
OLD_URL=$(grep -oP 'http://[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' /tmp/site/backup.sql | head -1)

if [ ! -z "$OLD_IP" ]; then
    wp search-replace "$OLD_URL" "$SITE_URL" --allow-root --path=/var/www/html
fi

# --------------------------
# Restart services
# --------------------------
systemctl enable httpd
systemctl restart httpd