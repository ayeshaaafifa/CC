#!/usr/bin/env bash
# Usage: bash health-check.sh <backend-ip>...
log="$HOME/backend-health.log"
declare -A down

while true; do
  for ip in "$@"; do
    if curl -fsS --max-time 5 -o /dev/null "http://$ip/"; then
      if [[ ${down[$ip]:-0} == 1 ]]; then msg="RECOVERY $ip is UP"; else msg="OK $ip is UP"; fi
      down[$ip]=0
    else
      msg="ALERT $ip is DOWN"
      down[$ip]=1
    fi
    echo "$(date '+%F %T') $msg" | tee -a "$log"
  done
  sleep 30
done
