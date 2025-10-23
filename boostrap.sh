#!/bin/bash
set -eux pipefail 
apt-get update
apt-get -y install bind9
apt-get -y install bind9utils
apt-get -y install bind9-doc

cp /vagrant/config/named /etc/default
sudo cp /etc/bind/named.conf.options /etc/bind/named.conf.options.backup
# Copiar el archivo de configuración al directorio compartido
sudo cp /vagrant/config/named.conf.options /etc/bind/
# sudo /usr/sbin/named-checkconf
sudo cp /vagrant/config/named.conf.local /etc/bind/
sudo cp /vagrant/config/alfonso.test.dns /var/lib/bind/
sudo cp /vagrant/config/alfonso.test.rev /var/lib/bind/
systemctl restart bind9
systemctl restart named
