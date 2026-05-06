#!/bin/bash
set -e

echo "🚀 Starting optimized Xray..."

sudo apt-get update -y
sudo apt-get install -y curl wget unzip

XRAY_VERSION=$(curl -s https://api.github.com/repos/XTLS/Xray-core/releases/latest | grep tag_name | cut -d'"' -f4)
wget -q https://github.com/XTLS/Xray-core/releases/download/${XRAY_VERSION}/Xray-linux-64.zip -O /tmp/xray.zip

sudo unzip -o /tmp/xray.zip -d /usr/local/bin/
sudo chmod +x /usr/local/bin/xray

sudo mkdir -p /etc/xray /var/log

cat > /etc/xray/config.json << 'EOL'
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "0.0.0.0",
    "port": 443,
    "protocol": "vless",
    "settings": {
      "clients": [{"id": "a4eedc5e-89e8-4b2b-9b78-50b03fc22d67", "level": 0}],
      "decryption": "none"
    },
    "streamSettings": {
      "network": "xhttp",
      "xhttpSettings": {"path": "/api/v2/update", "mode": "packet-up"}
    },
    "sniffing": {"enabled": true, "destOverride": ["http", "tls"]}
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOL

# شروع Xray
nohup sudo /usr/local/bin/xray run -config /etc/xray/config.json > /var/log/xray.log 2>&1 &

# === قوی‌ترین اسکریپت زنده نگه داشتن ===
while true; do
    echo "[$(date)] Keep-alive ping - $(openssl rand -hex 8)" >> /var/log/keepalive.log
    curl -s https://api.github.com/zen > /dev/null 2>&1 || true
    sleep 90
done &
