# Interview talking points — Project 1

**"Walk me through hardening a Linux server."**
SSH key-only + no root → firewall default-deny → fail2ban → auto security updates →
auditd on identity files → kernel sysctl → verify with checklist. Mention lockout safety:
validate sshd config, keep second session open, dry-run with --check --diff.

**"How do you do this across 15 servers?"**
Ansible inventory + idempotent role; re-runs converge drift; checklist script audits
servers built by hand. (Mirrors real fleet checklist experience — no employer details.)

**"What can go wrong?"**
SSH lockout, firewall blocking app ports, fail2ban banning your own IP, updates
restarting services. Mitigations: check mode, staged rollout, allowlist management IP.

**Failure I fixed while building:** _(fill in after first VM run — real story beats theory)_

**Next iteration:** RHEL/firewalld support, CIS scoring, Molecule CI tests.
