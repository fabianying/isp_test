#!/bin/zsh

LOGFILE="$HOME/Desktop/isp_report_v3_1sec.csv"
ROUTER_IP=$(netstat -rn | grep default | awk '{print $2}' | head -n 1)

if [ ! -f "$LOGFILE" ]; then
    echo "Timestamp,Line_Status,DNS_Status,Latency_ms,Router_Status,Interface" > "$LOGFILE"
fi

echo "Monitoring Started (1-second intervals). Logging to Desktop/isp_report_v3_1sec.csv"
echo "Press [CTRL+C] to stop."

while true; do
    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
    INTERFACE=$(route get default 2>/dev/null | grep interface | awk '{print $2}')
    
    # 1. Test Line & Latency (0.5s timeout to keep the loop fast)
    # Using -W 500 (milliseconds) to ensure we don't wait too long if the line is dead
    PING_OUT=$(ping -c 1 -W 500 8.8.8.8 2>/dev/null)
    if [ $? -eq 0 ]; then
        LINE="UP"
        LATENCY=$(echo "$PING_OUT" | grep 'time=' | awk -F'time=' '{print $2}' | awk '{print $1}')
    else
        LINE="DOWN"
        LATENCY="0"
    fi

    # 2. Test DNS
    if nslookup -timeout=1 google.com > /dev/null 2>&1; then
        DNS="UP"
    else
        DNS="DOWN"
    fi

    # 3. Test Router
    if ping -c 1 -W 500 "$ROUTER_IP" > /dev/null 2>&1; then
        ROUTER="UP"
    else
        ROUTER="DOWN"
    fi

    echo "$TIMESTAMP,$LINE,$DNS,$LATENCY,$ROUTER,$INTERFACE" >> "$LOGFILE"
    
    # Precise 1-second delay
    sleep 1
done