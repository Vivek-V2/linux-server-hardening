#!/usr/bin/env bash
# Security baseline checklist — read-only, safe to run anywhere.
# Usage: bash checklist.sh   (some checks need sudo for full detail)
set -u
pass=0; fail=0
check() { # name, command...
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "PASS  $name"; pass=$((pass+1));
  else echo "FAIL  $name"; fail=$((fail+1)); fi
}
sshd_val() { sudo sshd -T 2>/dev/null | awk -v k="$1" '$1==k{print $2}'; }

echo "== Linux hardening checklist: $(hostname) $(date -Is) =="
[ "$(sshd_val permitrootlogin)" = "no" ]        && check "SSH root login disabled" true        || check "SSH root login disabled" false
[ "$(sshd_val passwordauthentication)" = "no" ] && check "SSH password auth disabled" true     || check "SSH password auth disabled" false
check "UFW active"            bash -c 'sudo ufw status | grep -q "Status: active"'
check "fail2ban running"      systemctl is-active --quiet fail2ban
check "auditd running"        systemctl is-active --quiet auditd
check "unattended-upgrades"   grep -q 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades
check "SYN cookies on"        bash -c '[ "$(sysctl -n net.ipv4.tcp_syncookies)" = 1 ]'
check "IP forwarding off"     bash -c '[ "$(sysctl -n net.ipv4.ip_forward)" = 0 ]'
check "No UID 0 besides root" bash -c '[ "$(awk -F: "\$3==0" /etc/passwd | wc -l)" = 1 ]'
check "No empty passwords"    bash -c '! sudo awk -F: "\$2==\"\"" /etc/shadow | grep -q .'
echo "== Result: $pass passed, $fail failed =="
[ "$fail" -eq 0 ]
