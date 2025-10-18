#!/bin/sh
# squid server IP
#SQUID_SERVER="192.168.128.103"
#SQUID_SERVER="10.2.160.151"
# Interface connected to Internet
INTERNET="eth0"
# Interface connected to LAN
LAN_IN="eth1"
# Squid port
#SQUID_PORT="3128"
# DO NOT MODIFY BELOW
# Clean old firewall
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X
iptables -t mangle -F
iptables -t mangle -X
# Load IPTABLES modules for NAT and IP conntrack support
modprobe ip_conntrack
modprobe ip_conntrack_ftp
# For win xp ftp client
#modprobe ip_nat_ftp
echo 1 > /proc/sys/net/ipv4/ip_forward
# Setting default filter policy
# JRB 20090507 Too much stuff breaks here and we're already
# behind a firewall, so 
#iptables -P INPUT DROP
# NEW DEFAULT RULE
iptables -P INPUT ACCEPT
iptables -P OUTPUT ACCEPT
# Unlimited access to loop back
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT
# Allow UDP, DNS and Passive FTP
iptables -A INPUT -i $INTERNET -m state --state ESTABLISHED,RELATED -j ACCEPT
# JRB 20090507 Allow ssh traffic into server
# Point is moot since we accept everything now
#iptables -A INPUT -p tcp --dport ssh -j ACCEPT
# JRB 20090507 Allow all portmap stuff
# Ditto here, the point is moot
#
#
#
#
#
#iptables -A INPUT -p tcp --dport 111 -j ACCEPT
# set this system as a router for Rest of LAN
iptables --table nat --append POSTROUTING --out-interface $INTERNET -j MASQUERADE
iptables --append FORWARD --in-interface $LAN_IN -j ACCEPT
# Requests from 192.168.128.x that are directly TO Dante's Private side 
# NIC are NOT to be forwarded on
# NO WERKEY DOST THINE FOLLOWING LINE
# iptables -A INPUT -i $LAN_IN -p tcp --dport 80 -d 192.168.128.103 -j ACCEPT
# unlimited access to LAN
iptables -A INPUT -i $LAN_IN -j ACCEPT
iptables -A OUTPUT -o $LAN_IN -j ACCEPT
# Requests from 192.168.128.x that are directly TO Dante's Private side 
# NIC are NOT to be forwarded on
#iptables -t nat -I PREROUTING -i eth1 -d 192.168.128.103 -p tcp --dport 80 -j ACCEPT
# DNAT port 80 request comming from LAN systems to squid 3128 ($SQUID_PORT) aka transparent proxy
#iptables -t nat -A PREROUTING -i $LAN_IN -p tcp --dport 80 -j DNAT --to $SQUID_SERVER:$SQUID_PORT
# if it is same system
#iptables -t nat -A PREROUTING -i $INTERNET -p tcp --dport 80 -j REDIRECT --to-port $SQUID_PORT
# DROP everything and Log it
# iptables -A INPUT -j LOG
# iptables -A INPUT -j DROP
