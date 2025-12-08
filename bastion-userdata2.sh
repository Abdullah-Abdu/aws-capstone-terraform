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

DBUser1="${db_username1}"
DBPass1="${db_password1}"
DBName1="${db_name1}"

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



#mysql <<EOF
#CREATE DATABASE wordpressdb;
#CREATE USER 'wpuser'@'localhost' IDENTIFIED BY 'mysecretpassword';
#GRANT ALL PRIVILEGES ON wordpressdb.* TO 'wpuser'@'localhost';
#FLUSH PRIVILEGES;
#EOF




sed -i "s/'database_name_here'/'$DBName1'/g" /var/www/html/wp-config.php
sed -i "s/'username_here'/'$DBUser1'/g" /var/www/html/wp-config.php
sed -i "s/'password_here'/'$DBPass1'/g" /var/www/html/wp-config.php
sed -i "s/'localhost'/'$DBHost'/g" /var/www/html/wp-config.php



systemctl restart httpd
systemctl restart mariadb
