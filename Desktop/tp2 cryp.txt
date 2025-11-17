#!/bin/bash

# TP: Web Server Security (HTTPS)
# Using original TP credentials: myuserid / mypasswd

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Functions
print_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    print_error "This script must be run as root. Use sudo."
    exit 1
fi

# Set domain for eslem
DOMAIN="eslem.com"
SITE_NAME="www.eslem.com"

print_info "Starting TP implementation for: $SITE_NAME"
print_info "Using TP default credentials - Username: myuserid, Password: mypasswd"

# ==========================================
# PART 1: Unsecured Web Application
# ==========================================

print_info "=== PART 1: Unsecured Web Application ==="

# I. Install tools
print_info "Installing required tools..."
apt-get update
apt-get install -y apache2 php libapache2-mod-php openssl wireshark tshark

# II.1.a Start Apache
print_info "Starting Apache server..."
systemctl start apache2
systemctl enable apache2

# II.1.b Configure hosts file
print_info "Configuring /etc/hosts..."
echo "127.0.0.1    $SITE_NAME" >> /etc/hosts
echo "127.0.0.1    $DOMAIN" >> /etc/hosts

# II.1.d Create website directory and files
print_info "Creating unsecured website..."
mkdir -p /var/www/monsite

# Create accueil.html (exact copy from TP)
cat > /var/www/monsite/accueil.html << 'EOF'
<html>
<head>
<title>
Login page
</title>
</head>
<body>
<h1 style="font-family:Comic Sans Ms;text-align="center";font-size:20pt;color:#00FF00;>
Simple Login Page
</h1>
<form name="login" method="post" action="bienvenue.php">
Username<input type="text" name="userid"/>
Password<input type="password" name="passwd"/>
<input type="submit" name="Submit" value="Login">
<input type="reset" value="Cancel"/>
</form>
</body>
</html>
EOF

# Create bienvenue.php (EXACT copy from TP with original credentials)
cat > /var/www/monsite/bienvenue.php << 'EOF'
<html>
<head>
<title>
Bienvenue
</title>
</head>
<body>
<?php
$myusername=$_POST['userid'];
$mypassword=$_POST['passwd'];
if($myusername=='myuserid' && $mypassword=='mypasswd'){
echo "bienvenue";
}
else {
echo "Wrong Username or Password";
}
?>
</body>
</html>
EOF

# Set permissions
chown -R www-data:www-data /var/www/monsite
chmod -R 755 /var/www/monsite

# Configure Apache for unsecured site
print_info "Configuring Apache virtual host..."
cat > /etc/apache2/sites-available/monsite.conf << EOF
<VirtualHost *:80>
    ServerName $DOMAIN
    ServerAlias $SITE_NAME
    DocumentRoot /var/www/monsite
    DirectoryIndex accueil.html
    
    <Directory /var/www/monsite>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog \${APACHE_LOG_DIR}/monsite_error.log
    CustomLog \${APACHE_LOG_DIR}/monsite_access.log combined
</VirtualHost>
EOF

# Enable site and restart Apache
a2ensite monsite.conf
systemctl restart apache2

print_info "Unsecured site available at: http://$SITE_NAME"

# ==========================================
# PART 2: HTTPS Secure Configuration
# ==========================================

print_info "=== PART 2: HTTPS Secure Configuration ==="

# II.2.a Enable SSL module
print_info "Enabling SSL module..."
a2enmod ssl

# II.2.b Create SSL directory
mkdir -p /etc/apache2/ssl

# II.2.d Generate SSL certificate and private key
print_info "Generating SSL certificate for $DOMAIN..."
openssl req -x509 -nodes -days 365 -newkey rsa:1024 \
    -keyout /etc/apache2/ssl/apache.key \
    -out /etc/apache2/ssl/apache.crt \
    -subj "/C=FR/ST=State/L=City/O=Organization/CN=$DOMAIN"

# II.2.e View private key
print_info "Private key content:"
cat /etc/apache2/ssl/apache.key

# II.2.f View certificate content
print_info "Certificate content:"
openssl x509 -in /etc/apache2/ssl/apache.crt -purpose -text -noout

# II.2.g Create secured site directory
print_info "Creating secured website..."
mkdir -p /var/www/monsite2
cp /var/www/monsite/* /var/www/monsite2/

# II.2.h Modify accueil.html for secured site (as per TP instructions)
sed -i 's/Simple Login Page/Simple Secured Login Page/' /var/www/monsite2/accueil.html

# Set permissions for secured site
chown -R www-data:www-data /var/www/monsite2
chmod -R 755 /var/www/monsite2

# II.2.i Configure SSL virtual host
print_info "Configuring SSL virtual host..."
cat > /etc/apache2/sites-available/monsite-ssl.conf << EOF
<VirtualHost *:443>
    ServerName $DOMAIN
    ServerAlias $SITE_NAME
    DocumentRoot /var/www/monsite2
    DirectoryIndex accueil.html
    
    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/apache.crt
    SSLCertificateKeyFile /etc/apache2/ssl/apache.key
    
    <Directory /var/www/monsite2>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog \${APACHE_LOG_DIR}/monsite2_ssl_error.log
    CustomLog \${APACHE_LOG_DIR}/monsite2_ssl_access.log combined
</VirtualHost>
EOF

# Enable SSL site
a2ensite monsite-ssl.conf

# II.2.h Verify port 443 is listening
print_info "Configuring port 443..."
if ! grep -q "Listen 443" /etc/apache2/ports.conf; then
    echo "Listen 443" >> /etc/apache2/ports.conf
fi

# Additional configurations from Remarques
print_info "Applying additional configurations..."

# Create symbolic link for default-ssl
ln -sf ../sites-available/default-ssl.conf /etc/apache2/sites-enabled/default-ssl.conf

# Create fqdn.conf to fix warnings
mkdir -p /etc/apache2/conf-available
echo "ServerName localhost" > /etc/apache2/conf-available/fqdn.conf
a2enconf fqdn

# Enable additional modules
a2enmod rewrite

# Final Apache restart
print_info "Final Apache restart..."
systemctl restart apache2

# ==========================================
# Verification and Testing
# ==========================================

print_info "=== Verification ==="

# Check for errors
print_info "Checking for Apache errors..."
tail -n 5 /var/log/apache2/error.log

# Test sites
print_info "Testing site accessibility..."
curl -I http://$SITE_NAME

# Check listening ports
print_info "Checking listening ports..."
netstat -tulpn | grep -E '(:80|:443)'

# ==========================================
# Wireshark Analysis Instructions
# ==========================================

print_info "=== Wireshark Analysis Instructions ==="

# Create analysis script
cat > /tmp/wireshark_tp_analysis.sh << 'EOF'
#!/bin/bash
echo "=== Wireshark Analysis Guide for TP ==="
echo ""
echo "TP DEFAULT CREDENTIALS:"
echo "Username: myuserid"
echo "Password: mypasswd"
echo ""
echo "1. HTTP ANALYSIS (Unsecured - Visible credentials):"
echo "   sudo wireshark"
echo "   - Capture on: lo interface"
echo "   - Filter: http && http.request.method == POST"
echo "   - Access: http://www.eslem.com"
echo "   - Login with: myuserid / mypasswd"
echo "   - In Wireshark, look for POST request with visible credentials!"
echo ""
echo "2. HTTPS ANALYSIS (Secured - Encrypted):"
echo "   sudo wireshark"
echo "   - Capture on: lo interface"
echo "   - Filter: tls"
echo "   - Access: https://www.eslem.com"
echo "   - Accept security warning (self-signed certificate)"
echo "   - Login with: myuserid / mypasswd"
echo "   - In Wireshark, you will see TLS handshake and encrypted data"
echo ""
echo "3. WHAT TO OBSERVE (as per TP requirements):"
echo "   - Three-way handshake (in both)"
echo "   - GET request for accueil.html (in both)"
echo "   - TCP/ACK packets (in both)"
echo "   - POST request with login/password:"
echo "     * HTTP: Visible in plain text"
echo "     * HTTPS: Encrypted in TLS"
echo ""
echo "4. WIRESHARK FILTERS:"
echo "   http && http.request.method == POST"
echo "   tls"
echo "   tcp.port == 80"
echo "   tcp.port == 443"
EOF

chmod +x /tmp/wireshark_tp_analysis.sh

# ==========================================
# Final Information
# ==========================================

print_info "=== TP COMPLETED SUCCESSFULLY ==="
echo ""
print_info "Sites created:"
print_info "1. Unsecured HTTP site: http://$SITE_NAME"
print_info "2. Secured HTTPS site: https://$SITE_NAME"
echo ""
print_info "TP DEFAULT CREDENTIALS:"
print_info "Username: myuserid"
print_info "Password: mypasswd"
echo ""
print_info "What to test (as per TP requirements):"
print_info "1. Access both sites and login with the credentials above"
print_info "2. Use Wireshark to analyze:"
print_info "   - Three-way handshake"
print_info "   - GET request for accueil.html"
print_info "   - TCP/ACK packets"
print_info "   - POST request with login/password"
print_info "3. Compare HTTP (plain text) vs HTTPS (encrypted)"
echo ""
print_warning "For HTTPS site: Browser will show security warning"
print_warning "This is normal - certificate is self-signed for TP"
print_warning "Accept the exception to proceed with testing"
echo ""
print_info "Files created:"
print_info "- Unsecured site: /var/www/monsite/"
print_info "- Secured site: /var/www/monsite2/"
print_info "- SSL Certificate: /etc/apache2/ssl/apache.crt"
print_info "- SSL Private Key: /etc/apache2/ssl/apache.key"
print_info "- Wireshark guide: /tmp/wireshark_tp_analysis.sh"
echo ""
print_info "Quick test commands:"
echo "  firefox http://www.eslem.com"
echo "  firefox https://www.eslem.com"
echo "  sudo /tmp/wireshark_tp_analysis.sh"

aadi : 


# 1. تثبيت الأدوات
sudo apt-get update
sudo apt-get install -y apache2 php libapache2-mod-php openssl wireshark tshark

# 2. تشغيل الخادم
sudo systemctl start apache2
sudo systemctl enable apache2

# 3. إعداد النطاق
echo "127.0.0.1    www.eslem.com" | sudo tee -a /etc/hosts
echo "127.0.0.1    eslem.com" | sudo tee -a /etc/hosts

# 4. إنشاء الموقع غير الآمن (HTTP)
sudo mkdir -p /var/www/monsite
cd /var/www/monsite

# إنشاء ملف accueil.html
sudo tee accueil.html << 'EOF'
<html>
<head>
<title>Login page</title>
</head>
<body>
<h1 style="font-family:Comic Sans Ms;text-align="center";font-size:20pt;color:#00FF00;">
Simple Login Page
</h1>
<form name="login" method="post" action="bienvenue.php">
Username<input type="text" name="userid"/>
Password<input type="password" name="passwd"/>
<input type="submit" name="Submit" value="Login">
<input type="reset" value="Cancel"/>
</form>
</body>
</html>
EOF

# إنشاء ملف bienvenue.php
sudo tee bienvenue.php << 'EOF'
<html>
<head>
<title>Bienvenue</title>
</head>
<body>
<?php
$myusername=$_POST['userid'];
$mypassword=$_POST['passwd'];
if($myusername=='myuserid' && $mypassword=='mypasswd'){
echo "bienvenue eslem";
}
else {
echo "Wrong Username or Password";
}
?>
</body>
</html>
EOF

# الصلاحيات
sudo chown -R www-data:www-data /var/www/monsite
sudo chmod -R 755 /var/www/monsite

# 5. إعداد Apache للموقع HTTP
sudo tee /etc/apache2/sites-available/monsite.conf << EOF
<VirtualHost *:80>
    ServerName eslem.com
    ServerAlias www.eslem.com
    DocumentRoot /var/www/monsite
    DirectoryIndex accueil.html
    
    <Directory /var/www/monsite>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog \${APACHE_LOG_DIR}/monsite_error.log
    CustomLog \${APACHE_LOG_DIR}/monsite_access.log combined
</VirtualHost>
EOF

# تفعيل الموقع HTTP
sudo a2ensite monsite.conf
sudo systemctl restart apache2

# 6. إنشاء الموقع الآمن (HTTPS)
sudo a2enmod ssl
sudo mkdir -p /etc/apache2/ssl

# إنشاء الشهادة SSL
sudo openssl req -x509 -nodes -days 365 -newkey rsa:1024 -keyout /etc/apache2/ssl/apache.key -out /etc/apache2/ssl/apache.crt -subj "/C=FR/ST=Ile-de-France/L=Paris/O=ESLEM Corp/CN=eslem.com/emailAddress=admin@eslem.com"

# إنشاء الموقع الآمن
sudo mkdir -p /var/www/monsite2
sudo cp /var/www/monsite/* /var/www/monsite2/

# تعديل الملف للتمييز
sudo sed -i 's/Simple Login Page/Simple Secured Login Page - ESLEM/' /var/www/monsite2/accueil.html
sudo sed -i 's/Wrong Username or Password/Accès refusé - Site sécurisé ESLEM/' /var/www/monsite2/bienvenue.php

# الصلاحيات للموقع الآمن
sudo chown -R www-data:www-data /var/www/monsite2
sudo chmod -R 755 /var/www/monsite2

# 7. إعداد Apache للموقع HTTPS
sudo tee /etc/apache2/sites-available/monsite-ssl.conf << EOF
<VirtualHost *:443>
    ServerName eslem.com
    ServerAlias www.eslem.com
    DocumentRoot /var/www/monsite2
    DirectoryIndex accueil.html
    
    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/apache.crt
    SSLCertificateKeyFile /etc/apache2/ssl/apache.key
    
    <Directory /var/www/monsite2>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog \${APACHE_LOG_DIR}/monsite2_ssl_error.log
    CustomLog \${APACHE_LOG_DIR}/monsite2_ssl_access.log combined
</VirtualHost>
EOF

# تفعيل الموقع HTTPS
sudo a2ensite monsite-ssl.conf

# 8. التأكد من منفذ 443
echo "Listen 443" | sudo tee -a /etc/apache2/ports.conf

# 9. الإعدادات الإضافية
sudo mkdir -p /etc/apache2/conf-available
echo "ServerName localhost" | sudo tee /etc/apache2/conf-available/fqdn.conf
sudo a2enconf fqdn
sudo a2enmod rewrite

# 10. التشغيل النهائي
sudo systemctl restart apache2

# 11. الاختبار
echo "يمكنك الآن اختبار:"
echo "الموقع HTTP: http://www.eslem.com"
echo "الموقع HTTPS: https://www.eslem.com"
echo "لتحليل الحركة: sudo wireshark"

# 12. التحقق من العمل
sudo systemctl status apache2
sudo tail -n 5 /var/log/apache2/error.log


طريقة الاستخدام:
انسخ كل الأوامر من فوق

الصقها في الطرفية (Terminal) واحدة تلو الأخرى

أدخل كلمة السر عندما يطلب منك sudo

أو احفظها في ملف وشغلها:
bash
# احفظ الأوامر في ملف
nano commands.txt
# الصق جميع الأوامر وحفظ

# شغلهم سطر بسطر
while read line; do
    echo "تشغيل: $line"
    eval $line
done < commands.txt
