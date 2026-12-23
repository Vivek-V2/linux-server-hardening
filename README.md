# Linux Server Hardening

Ansible playbook + Bash checklist that takes a fresh Ubuntu/Debian server to a
sensible security baseline, then verifies it and prints a pass/fail report.

Built from patterns I use in production operations: repeatable server builds,
checklist verification across fleets, and least-privilege access by default.

## What it does

| Area | Controls |
|---|---|
| SSH | Key-only auth, no root login, no password auth, limited auth tries, idle timeout |
| Firewall | UFW default-deny inbound, SSH + explicitly allowed ports only |
| Brute force | fail2ban jail for SSH |
| Updates | unattended-upgrades for security patches |
| Audit | auditd rules for identity files, sudoers, SSH config |
| Kernel | sysctl: SYN cookies, rp_filter, no IP forwarding, restricted dmesg |
| Accounts | Password ageing, umask 027, locked system accounts check |

## Architecture

```
Control node (Ansible) ──SSH──▶ Target server(s)
        │                            │
        └── checklist.sh ──verify──▶ pass/fail report
```

## Quick start

```bash
# 1. Edit inventory with your server
cp ansible/inventory.example.ini ansible/inventory.ini

# 2. Dry run first — always
ansible-playbook -i ansible/inventory.ini ansible/site.yml --check --diff

# 3. Apply
ansible-playbook -i ansible/inventory.ini ansible/site.yml

# 4. Verify on the target
scp scripts/checklist.sh user@server:/tmp/ && ssh user@server 'bash /tmp/checklist.sh'
```

## Design decisions (interview talking points)

1. **Idempotent by design** — safe to re-run; handlers restart services only on change.
2. **Check mode first** — `--check --diff` shows exactly what will change before touching production.
3. **Verify separately from apply** — the checklist is plain Bash with no Ansible dependency,
   so it can audit servers that were built by hand.
4. **Fail-safe SSH** — config is validated with `sshd -t` before restart; keep a second
   session open during first run to avoid lockout.

## What I learned / would do next

- Add Rocky/RHEL support (firewalld, SELinux checks)
- CIS Benchmark scoring output (pass % per section)
- Molecule tests with Docker targets in CI

## Safety

Test on a VM first. Hardening can lock you out of SSH if keys are not in place.
