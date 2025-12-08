#!/bin/bash


set -e

exec 2>/tmp/errors.txt

trap 'echo "Error occurred in script at line $LINENO: command: $BASH_COMMAND" >> /tmp/errors.txt' ERR


RAW_ENDPOINT="${rds_endpoint}"

DBHost=$(echo "$RAW_ENDPOINT" | sed 's/:3306//')
DBUser="wpuser"
DBPass="password3141!"
DBName="wordpress"

dnf update -y
dnf install httpd mariadb1011-server.x86_64 unzip wget php php-mysqlnd php-fpm php-json php-mbstring php-xml php-gd -y
wget https://wordpress.org/latest.tar.gz
tar -xzvf latest.tar.gz
cp -R wordpress/* /var/www/html/
systemctl enable --now httpd mariadb
systemctl start httpd mariadb
cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php
chown -R apache:apache /var/www/html/
chmod -R 755 /var/www/html/




sed -i "s/'database_name_here'/'$DBName'/g" /var/www/html/wp-config.php
sed -i "s/'username_here'/'$DBUser'/g" /var/www/html/wp-config.php
sed -i "s/'password_here'/'$DBPass'/g" /var/www/html/wp-config.php
sed -i "s/'localhost'/'$DBHost'/g" /var/www/html/wp-config.php




systemctl restart httpd mariadb
