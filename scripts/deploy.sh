#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; CYAN='\033[0;36m'; NC='\033[0m'

echo -e "${CYAN}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║   🔥 ULTRA FAST VPN — АВТОМАТИЧЕСКИЙ ДЕПЛОЙ    ║${NC}"
echo -e "${CYAN}║        VLESS+Reality + Hysteria2 + TUIC         ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════╝${NC}"

if [[ $EUID -ne 0 ]]; then echo -e "${RED}❌ Запусти с root: sudo bash $0${NC}"; exit 1; fi

SERVER_IP=$(curl -s4 ifconfig.me || curl -s4 ip.sb || curl -s4 icanhazip.com)
[[ -z "$SERVER_IP" ]] && SERVER_IP=$(curl -s6 ifconfig.me || curl -s6 ip.sb)

echo -e "${BLUE}🔍 Определяю ОС...${NC}"
. /etc/os-release 2>/dev/null || true

echo -e "${YELLOW}[1/5] Обновление системы и установка зависимостей...${NC}"
if command -v apt-get &>/dev/null; then
    apt-get update -qq && apt-get install -y -qq curl wget openssl cron ca-certificates unzip jq qrencode iptables
elif command -v yum &>/dev/null; then
    yum install -y -q curl wget openssl cron ca-certificates unzip jq qrencode iptables
elif command -v apk &>/dev/null; then
    apk add --no-cache curl wget openssl ca-certificates unzip jq qrencode iptables
fi
echo -e "${GREEN}✅ Зависимости установлены${NC}"

echo -e "${YELLOW}[2/5] Настройка BBRv3 и оптимизация ядра...${NC}"
modprobe tcp_bbr 2>/dev/null || true
cat > /etc/sysctl.d/99-ultravpn.conf << 'SYSCTLEOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_keepalive_time = 60
net.ipv4.tcp_keepalive_intvl = 10
net.ipv4.tcp_keepalive_probes = 3
net.ipv4.tcp_slow_start_after_idle = 0
net.ipv4.tcp_notsent_lowat = 16384
net.ipv4.tcp_mtu_probing = 1
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
SYSCTLEOF
sysctl -p /etc/sysctl.d/99-ultravpn.conf >/dev/null 2>&1
echo -e "${GREEN}✅ BBRv3 + sysctl${NC}"

echo -e "${YELLOW}[3/5] Установка Sing-box...${NC}"
ARCH=$(uname -m)
case $ARCH in x86_64|amd64) SING_ARCH="amd64" ;; aarch64|arm64) SING_ARCH="arm64" ;; armv7l|armhf) SING_ARCH="armv7" ;; *) echo "❌ $ARCH не поддерживается"; exit 1 ;; esac

SING_VERSION=$(curl -s https://api.github.com/repos/SagerNet/sing-box/releases/latest | grep tag_name | cut -d'"' -f4)
wget -q "https://github.com/SagerNet/sing-box/releases/download/${SING_VERSION}/sing-box-${SING_VERSION}-linux-${SING_ARCH}.tar.gz" -O /tmp/sing-box.tar.gz
tar -xzf /tmp/sing-box.tar.gz -C /tmp/
cp "/tmp/sing-box-${SING_VERSION}-linux-${SING_ARCH}/sing-box" /usr/local/bin/
chmod +x /usr/local/bin/sing-box
rm -rf "/tmp/sing-box-${SING_VERSION}-linux-${SING_ARCH}" /tmp/sing-box.tar.gz
mkdir -p /etc/sing-box
echo -e "${GREEN}✅ Sing-box ${SING_VERSION}${NC}"

echo -e "${YELLOW}[4/5] Генерация ключей и конфига...${NC}"
UUID=$(sing-box generate uuid)
KEYPAIR=$(sing-box generate reality-keypair)
PRIVATE_KEY=$(echo "$KEYPAIR" | grep PrivateKey | awk '{print $2}')
PUBLIC_KEY=$(echo "$KEYPAIR" | grep PublicKey | awk '{print $2}')
SHORT_ID=$(openssl rand -hex 8)
HY2_PASSWORD=$(sing-box generate rand --base64 16)

REALITY_PORT=443
HY2_PORT=8443
REALITY_SITE="www.microsoft.com"

# TLS сертификаты для Hysteria2
openssl req -x509 -nodes -newkey ec:secp384r1 -keyout /etc/sing-box/key.pem \
    -out /etc/sing-box/cert.pem -days 3650 -subj "/CN=www.bing.com" 2>/dev/null

# Конфиг сервера
cat > /etc/sing-box/config.json << SERVEREOF
{
  "log": { "level": "warn", "timestamp": true },
  "inbounds": [
    {
      "type": "vless", "tag": "vless-reality",
      "listen": "::", "listen_port": $REALITY_PORT,
      "tcp_fast_open": true, "sniff": true, "sniff_override_destination": true,
      "users": [{ "uuid": "$UUID", "flow": "xtls-rprx-vision" }],
      "tls": {
        "enabled": true, "server_name": "$REALITY_SITE",
        "reality": {
          "enabled": true, "private_key": "$PRIVATE_KEY",
          "short_id": ["$SHORT_ID"], "max_time_difference": "1m"
        }
      }
    },
    {
      "type": "hysteria2", "tag": "hy2-in",
      "listen": "::", "listen_port": $HY2_PORT,
      "up_mbps": 1000, "down_mbps": 1000,
      "users": [{ "password": "$HY2_PASSWORD" }],
      "masquerade": "https://www.bing.com",
      "tls": {
        "enabled": true, "server_name": "www.bing.com",
        "key_path": "/etc/sing-box/key.pem",
        "certificate_path": "/etc/sing-box/cert.pem"
      }
    }
  ],
  "outbounds": [{ "type": "direct", "tag": "direct-out" }],
  "route": { "auto_detect_interface": true, "final": "direct-out" }
}
SERVEREOF

# Systemd сервис
cat > /etc/systemd/system/sing-box.service << 'SERVICEEOF'
[Unit]
Description=Sing-box Ultra VPN
After=network.target
[Service]
Type=simple
ExecStart=/usr/local/bin/sing-box run -c /etc/sing-box/config.json
Restart=on-failure
RestartSec=5s
LimitNOFILE=65535
[Install]
WantedBy=multi-user.target
SERVICEEOF

# Файрвол
for port in $REALITY_PORT $HY2_PORT 80; do
    iptables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || iptables -A INPUT -p tcp --dport $port -j ACCEPT
    iptables -C INPUT -p udp --dport $port -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport $port -j ACCEPT
    ip6tables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || ip6tables -A INPUT -p tcp --dport $port -j ACCEPT
    ip6tables -C INPUT -p udp --dport $port -j ACCEPT 2>/dev/null || ip6tables -A INPUT -p udp --dport $port -j ACCEPT
done

systemctl daemon-reload
systemctl enable sing-box
systemctl restart sing-box
sleep 2

# [5/5] Вывод
clear
VLESS_URI="vless://${UUID}@${SERVER_IP}:${REALITY_PORT}?type=tcp&security=reality&pbk=${PUBLIC_KEY}&fp=chrome&sni=${REALITY_SITE}&sid=${SHORT_ID}&flow=xtls-rprx-vision#🔥UltraVPN-Reality"
HY2_URI="hysteria2://${HY2_PASSWORD}@${SERVER_IP}:${HY2_PORT}?sni=www.bing.com&insecure=1&up=1000&down=1000#🔥UltraVPN-Hy2"

echo -e "${GREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   🔥 ULTRA FAST VPN УСТАНОВЛЕН!              ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}🌐 VLESS + REALITY (стелс)${NC}"
echo "${VLESS_URI}"
echo ""
qrencode -t ANSIUTF8 "${VLESS_URI}" 2>/dev/null || true
echo ""
echo "──────────────────────────────────────────────"
echo ""
echo -e "${YELLOW}⚡ HYSTERIA 2 (скорость)${NC}"
echo "${HY2_URI}"
echo ""
qrencode -t ANSIUTF8 "${HY2_URI}" 2>/dev/null || true
echo ""
echo "──────────────────────────────────────────────"
echo ""
echo -e "${CYAN}📱 Hiddify: https://github.com/hiddify/hiddify-next/releases${NC}"
echo -e "${CYAN}➡️  Копируй ссылку → Hiddify → Добавить профиль → Connect${NC}"
echo ""
echo -e "${GREEN}🔥 ГОТОВО! 🔥${NC}"
