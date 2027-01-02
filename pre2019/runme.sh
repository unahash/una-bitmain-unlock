#!/bin/sh
# UNA Bitmain Unlock — start SSH (dropbear) and keep the session alive
LOG=/tmp/upgrade_result

echo "=== UNLOCK START ===" >> $LOG

# Generate host key if missing
mkdir -p /etc/dropbear
[ -f /etc/dropbear/dropbear_rsa_host_key ] || dropbearkey -t rsa -f /etc/dropbear/dropbear_rsa_host_key >> $LOG 2>&1

# Start dropbear if not running
pgrep dropbear >/dev/null 2>&1 || dropbear -r /etc/dropbear/dropbear_rsa_host_key -p 22 >> $LOG 2>&1 &

echo "SSH (dropbear) running on port 22" >> $LOG
echo "UNLOCK_COMPLETE"

# Keep the process alive so the session is not killed
sleep 60000
