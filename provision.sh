#!/usr/bin/env bash
export DEBIAN_FRONTEND=noninteractive

# 1. Configuración del sistema, usuarios y contraseñas
useradd -m -s /bin/bash webmaster
echo "webmaster:webmaster" | chpasswd

useradd -m -s /bin/bash arturo
echo "arturo:arturo" | chpasswd

# Añadir usuarios al grupo www-data
usermod -aG www-data webmaster
usermod -aG www-data arturo

# 2. Generación del Certificado SSL Autofirmado Wildcard
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/alvaromateos.key \
  -out /etc/ssl/certs/alvaromateos.crt \
  -config /vagrant/files/common/openssl.cnf \
  -subj "/C=ES/ST=Granada/L=Granada/O=SRI/CN=*.alvaromateos.test"

# 3. Servidor DNS (Bind9)
apt-get update && apt-get install -y bind9 bind9utils

cp /vagrant/files/dns/named.conf.options /etc/bind/named.conf.options
cp /vagrant/files/dns/named.conf.local /etc/bind/named.conf.local
cp /vagrant/files/dns/db.alvaromateos.test /etc/bind/db.alvaromateos.test
cp /vagrant/files/dns/db.192.168.56 /etc/bind/db.192.168.56

# Fijar DNS local como primario de la propia máquina virtual
echo "nameserver 127.0.0.1" > /etc/resolv.conf

systemctl restart bind9

# 4. Servidor Web (Apache)
apt-get install -y apache2

# Habilitar módulos necesarios
a2enmod ssl
a2enmod rewrite
a2enmod authz_groupfile

# Copiar configuraciones y contraseñas
cp /vagrant/files/web/alvaromateos.conf /etc/apache2/sites-available/alvaromateos.conf
cp /vagrant/files/web/passwords /etc/apache2/passwords

# Crear archivo de grupos de Apache
echo "webadmin: webmaster" > /etc/apache2/groups
echo "desarrollo: arturo" >> /etc/apache2/groups

# Crear el DocumentRoot y las páginas de prueba
mkdir -p /var/www/alvaromateos.test/admin
echo "<h1>Bienvenido al dominio alvaromateos.test</h1>" > /var/www/alvaromateos.test/index.html
echo "<h1>Seccion Admin</h1>" > /var/www/alvaromateos.test/admin/index.html

# Asignar permisos correctos
chown -R www-data:www-data /var/www/alvaromateos.test
chmod -R 775 /var/www/alvaromateos.test

# Deshabilitar sitio por defecto y activar el nuevo
a2dissite 000-default.conf
a2ensite alvaromateos.conf

systemctl restart apache2

# 5. Servidor FTP (vsftpd)
apt-get install -y vsftpd

cp /vagrant/files/ftp/vsftpd.conf /etc/vsftpd.conf
cp /vagrant/files/ftp/chroot_list /etc/vsftpd.chroot_list

#Esta es la linea que limpia los archivos para que funcione en windows
tr -d '\r' < /vagrant/files/ftp/vsftpd.conf > /etc/vsftpd.conf 

systemctl restart vsftpd
