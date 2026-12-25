#!/usr/bin/env bash
# Read-only evidence collection. Writes only inside the output directory.
# Usage: collect-local.sh <output_dir> <case_id> <phase> <collector>
set -u
umask 077
out=$1 case_id=$2 phase=$3 collector=$4
mkdir -p "$out"

run() {
  local file=$1
  shift
  "$@" > "$out/$file" 2>&1 || true
}

run date.txt date -u +%Y-%m-%dT%H:%M:%SZ
run hostname.txt hostname
run id.txt id
run users.txt bash -c "getent passwd | cut -d: -f1,3,7"
run groups.txt getent group
run ps.txt ps -eo user,pid,ppid,stat,lstart,comm
run ss.txt ss -tulpn
run df.txt df -h
run free.txt free -h
run last.txt last -n 20
run ufw.txt ufw status verbose
run service.txt systemctl is-active nginx
run nginx_access.log tail -n 100 /var/log/nginx/access.log
run nginx_error.log tail -n 100 /var/log/nginx/error.log
run failed_logins.txt bash -c "grep -E 'sshd.*(Failed|Invalid user)' /var/log/auth.log | tail -n 100"
echo "$phase" > "$out/phase.txt"

{
  echo "case_id=$case_id"
  echo "source=$(hostname)"
  echo "collector=$collector"
  echo "time_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "phase=$phase"
  echo "script_version=1.0"
  bash --version | head -n 1
  ps --version
  ss --version
  df --version | head -n 1
  sha256sum --version | head -n 1
} > "$out/collection.log" 2>&1
