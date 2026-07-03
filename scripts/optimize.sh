#!/usr/bin/env bash
set -euo pipefail
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
if [[ $EUID -ne 0 ]]; then echo -e "${RED}❌ Нужны root права${NC}"; exit 1; fi
echo -e "${YELLOW}🚀 Оптимизация сети Ultra Fast VPN...${NC}"
cat > /etc/sysctl.d/99-ultravpn.conf << 'EOF'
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
EOF
sysctl -p /etc/sysctl.d/99-ultravpn.conf >/dev/null 2>&1
echo -e "${GREEN}✅ BBRv3 включён${NC}"
echo -e "${GREEN}✅ Рекомендуемый MTU на клиенте: 1280-1400${NC}"
echo -e "${GREEN}🚀 Done!${NC}"
