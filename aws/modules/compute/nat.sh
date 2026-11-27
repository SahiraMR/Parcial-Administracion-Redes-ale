#!/bin/bash
set -e

cat > /etc/sysctl.d/99-parcial-nat.conf <<'CONF'
net.ipv4.ip_forward=1
CONF

sysctl --system

cat > /usr/local/sbin/parcial-nat <<'SCRIPT'
#!/bin/bash
set -e

IFACE=$(ip route show default | awk 'NR==1 {print $5}')

iptables -P FORWARD DROP

# Restricciones redes privadas
iptables -A FORWARD -s 172.16.0.40/32 -d 10.0.0.0/8 -j DROP
iptables -A FORWARD -s 172.16.0.40/32 -d 172.16.0.0/12 -j DROP
iptables -A FORWARD -s 172.16.0.40/32 -d 192.168.0.0/16 -j DROP
iptables -A FORWARD -s 172.16.0.40/32 -d 169.254.0.0/16 -j DROP


iptables -A FORWARD \
  -m conntrack --ctstate ESTABLISHED,RELATED \
  -j ACCEPT

iptables -A FORWARD \
  -s 172.16.0.40/32 -o "$IFACE" \
  -p tcp -m multiport --dports 80,443 \
  -j ACCEPT

iptables -t nat -A POSTROUTING \
  -s 172.16.0.40/32 -o "$IFACE" \
  -j MASQUERADE
SCRIPT

chmod 700 /usr/local/sbin/parcial-nat

cat > /etc/systemd/system/parcial-nat.service <<'SERVICE'
[Unit]
Description=NAT controlado del parcial
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/parcial-nat
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now parcial-nat.service
