nano eslem
sudo apt update && sudo apt upgrade -y
sudo apt install open-vm-tools-desktop -y
sudo apt install open-vm-tools open-vm-tools-desktop -y
sudo reboot
sudo su
cd home
cd /home
ls
cd eslem
ls
chmod +x tp2.sh
./tp2.sh
cd /home/eslem
bash tp2.sh
chmod +x tp2.sh
bash tp2.sh
file tp2.sh
sudo apt install dos2unix -y
dos2unix tp2.sh
nano tp2.sh
bash tp2.sh
sudo bash tp2.sh
sudo systemctl status apache2 --no-pager -l
sudo nano /etc/apache2/ports.conf
sudo systemctl restart apache2
sudo systemctl status apache2.service
sudo apache2ctl configtest
sudo systemctl status apache2 --no-pager -l
sudo tail -n 10 /var/log/apache2/error.log
sudo ss -tulnp | grep :80
sudo netstat -tulnp | grep :80
sudo systemctl restart apache2
sudo nano /etc/apache2/ports.conf
sudo systemctl restart apache2
sudo nano /etc/apache2/ports.conf
sudo systemctl restart apache2
sudo nano /etc/apache2/ports.conf
sudo systemctl restart apache2
journalctl -xeu apache2.service
sudo journalctl -xeu apache2.service --no-pager | tail -n 30
sudo tail -n 20 /var/log/apache2/error.log
grep -R "Listen" /etc/apache2/
sudo nano /etc/apache2/ports.conf
sudo systemctl restart apache2
grep -R "Listen" /etc/apache2/
sudo grep -R "Listen" /etc/apache2/
sudo ls /etc/apache2/sites-enabled/
sudo cat /etc/apache2/sites-enabled/000-default.conf
sudo nano /etc/apache2/sites-enabled/000-default.conf
sudo cat /etc/apache2/sites-enabled/000-default.conf
sudo nano /etc/apache2/sites-enabled/000-default.conf
sudo systemctl restart apache2
grep -R "<VirtualHost" /etc/apache2/sites-enabled/
sudo nano /etc/apache2/sites-enabled/default-ssl.conf
ls -l /etc/apache2/sites-enabled/
sudo a2dissite default-ssl.conf
systemctl reload apache2
sudo systemctl start apache2
sudo ss -tulnp | grep -E ':80|:443'
sudo a2dissite default-ssl.conf
sudo a2dissite 000-default.conf
sudo a2ensite monsite.conf
sudo a2ensite monsite-ssl.conf
sudo nano /etc/apache2/ports.conf
sudo apache2ctl configtest
sudo systemctl start apache2
sudo ss -tulnp | grep -E ':80|:443'
apache2ctl -S
sudo ss -tulnp | grep apache2
sudo systemctl start apache2
sudo ss -tulnp | grep -E ':80|:443'
sudo lsof -i :80
sudo lsof -i :443
sudo systemctl start apache2
sudo reboot
exit
