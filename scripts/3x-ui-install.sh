#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'
echo -e "${CYAN}╔════════════════════════════════╗${NC}"
echo -e "${CYAN}║   📡 3X-UI + VLESS+REALITY    ║${NC}"
echo -e "${CYAN}╚════════════════════════════════╝${NC}"
if [[ $EUID -ne 0 ]]; then echo -e "${RED}❌ Запусти с root${NC}"; exit 1; fi
SERVER_IP=$(curl -s4 ifconfig.me || curl -s4 ip.sb || curl -s4 icanhazip.com)
modprobe tcp_bbr 2>/dev/null || true
cat > /etc/sysctl.d/99-ultravpn.conf << 'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.ipv4.tcp_rmem = 4096 87380 16777216
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_fastopen = 3
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF
sysctl -p /etc/sysctl.d/99-ultravpn.conf >/dev/null 2>&1
bash <(curl -Ls https://raw.githubusercontent.com/MaksZ93/3x-ui/master/install.sh) <<< "y"
for port in 443 80 2053; do
    iptables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || iptables -A INPUT -p tcp --dport $port -j ACCEPT
    ip6tables -C INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || ip6tables -A INPUT -p tcp --dport $port -j ACCEPT
done
echo -e "${GREEN}✅ 3X-UI: http://$SERVER_IP:2053${NC}"
echo -e "${YELLOW}➡️  В панели: Inbounds → Добавить → VLESS + Reality, flow: xtls-rprx-vision, target: www.microsoft.com${NC}"
