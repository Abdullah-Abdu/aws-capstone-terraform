#!/bin/bash


set -e

exec 2>/tmp/errors.txt

trap 'echo "Error occurred in script at line $LINENO: command: $BASH_COMMAND" >> /tmp/errors.txt' ERR

# RDS endpoint passed from terraform
RAW_ENDPOINT="${rds_endpoint}"
# Remove port if included
DBHost=$(echo "$RAW_ENDPOINT" | sed 's/:3306//')
#DBHost=$(echo "${rds_endpoint}" | sed 's/:3306//')
#DBHost="${rds_endpoint}"

DBUser="${db_username}"
DBPass="${db_password}"
DBName="${db_name}"

dnf update -y
dnf install httpd mariadb1011-server.x86_64 unzip wget php php-mysqlnd php-fpm php-json php-mbstring php-xml php-gd -y
wget https://wordpress.org/latest.tar.gz
tar -xzvf latest.tar.gz
cp -R wordpress/* /var/www/html/
systemctl enable --now httpd mariadb
systemctl start httpd mariadb
chown -R apache:apache /var/www/html/
chmod -R 755 /var/www/html/



#mysql <<EOF
#CREATE DATABASE wordpressdb;
#CREATE USER 'wpuser'@'localhost' IDENTIFIED BY 'mysecretpassword';
#GRANT ALL PRIVILEGES ON wordpressdb.* TO 'wpuser'@'localhost';
#FLUSH PRIVILEGES;
#EOF

cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php


sed -i "s/database_name_here/$DBNamessdb/" /var/www/html/wp-config.php
sed -i "s/username_here/$DBUser/" /var/www/html/wp-config.php
sed -i "s/password_here//$DBPass/" /var/www/html/wp-config.php
sed -i "s/'localhost'/'$DBHost'/g" /var/www/html/wp-config.php


systemctl restart httpd mariadb
