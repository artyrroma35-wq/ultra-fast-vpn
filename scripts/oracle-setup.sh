#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
if [[ $EUID -ne 0 ]]; then echo -e "${RED}❌ Запусти с root${NC}"; exit 1; fi
echo -e "${CYAN}╔══════════════════════════════════╗${NC}"
echo -e "${CYAN}║   🆓 ORACLE CLOUD SETUP          ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════╝${NC}"
# SWAP
if [[ $(swapon --show | wc -l) -eq 0 ]]; then
    fallocate -l 4G /swapfile; chmod 600 /swapfile; mkswap /swapfile; swapon /swapfile
    echo '/swapfile none swap sw 0 0' >> /etc/fstab
    echo -e "${GREEN}✅ 4GB SWAP${NC}"
fi
# Keepalive
cat > /usr/local/bin/keepalive.sh << 'KEOF'
#!/bin/bash
curl -s -o /dev/null https://www.google.com
curl -s -o /dev/null https://www.cloudflare.com
dd if=/dev/zero of=/dev/null bs=1M count=50 2>/dev/null
KEOF
chmod +x /usr/local/bin/keepalive.sh
echo "*/20 * * * * root /usr/local/bin/keepalive.sh >/dev/null 2>&1" > /etc/cron.d/ultravpn-keepalive
systemctl restart cron 2>/dev/null || service cron restart 2>/dev/null || true
echo -e "${GREEN}✅ Keepalive каждые 20 мин${NC}"
# Firewall
for port in 443 80 8443 8080; do
    iptables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || iptables -A INPUT -p tcp --dport $port -j ACCEPT
    iptables -C INPUT -p udp --dport $port -j ACCEPT 2>/dev/null || iptables -A INPUT -p udp --dport $port -j ACCEPT
done
iptables-save > /etc/iptables.rules 2>/dev/null || true
echo -e "${GREEN}✅ Firewall${NC}"
echo -e "${YELLOW}⚠️  В консоли Oracle открой в Security List: TCP 443,80,8443 + UDP 443,8443${NC}"
echo -e "${YELLOW}➡️  Теперь запусти: bash <(curl -Ls https://raw.githubusercontent.com/artyrroma35-wq/ultra-fast-vpn/main/scripts/deploy.sh)${NC}"
