#!/bin/sh
# SSH Enabler - запускает dropbear и удерживает CGI живым 1 час
LOG=/tmp/upgrade_result
echo "=== SSH ENABLER ===" >> $LOG

mkdir -p /config /etc/default
echo "NO_START=0" > /etc/default/dropbear

# Генерируем ключ если нет
[ -f /config/dropbear_rsa_host_key ] || dropbearkey -t rsa -f /config/dropbear_rsa_host_key 2>>$LOG

# Запускаем dropbear
killall dropbear 2>/dev/null
sleep 1
/usr/sbin/dropbear -p 22 -r /config/dropbear_rsa_host_key 2>>$LOG &
DPID=$!

sleep 2
echo "dropbear_pid=$DPID" >> $LOG
echo "status: $(ps w 2>&1 | grep dropbear | grep -v grep)" >> $LOG
echo "netstat: $(netstat -tln 2>&1 | grep :22)" >> $LOG
echo "SSH_READY"

# Удерживаем CGI живым 1 час
sleep 3600
