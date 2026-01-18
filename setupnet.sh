#!/bin/bash
echo "Não esqueça do padrão de ip de ambiente de homologa e ambiente de produção"
set -e

read -p "Interface de rede (ex: enp0s3): " IFACE
read -p "IP fixo (ex: 192.168.1.34): " IP
read -p "Máscara CIDR (ex: 24): " CIDR
read -p "Gateway (ex: 192.168.1.1): " GATEWAY

echo ">> Limpando configuração atual da interface"
ip addr flush dev "$IFACE"

echo ">> Parando DHCP"
systemctl stop dhclient@"$IFACE".service 2>/dev/null || true
pkill dhclient 2>/dev/null || true

echo ">> Aplicando IP fixo"
ip addr add "$IP/$CIDR" dev "$IFACE"
ip link set "$IFACE" up

echo ">> Ajustando rota default"
ip route replace default via "$GATEWAY" dev "$IFACE"

echo ">> Persistindo configuração de rede"
cp /etc/network/interfaces /etc/network/interfaces.bak

cat > /etc/network/interfaces <<EOF
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto $IFACE
iface $IFACE inet static
    address $IP/$CIDR
    gateway $GATEWAY
EOF

echo ">> Desativando IPv6 (kernel)"

cat >> /etc/sysctl.conf <<EOF

# Desativar IPv6
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
EOF

sysctl -p

echo "Configuração concluída com sucesso."
echo "Recomendado reboot para validação final."
