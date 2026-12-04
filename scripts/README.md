# Scripts

Bash, Zsh, and PowerShell automation is part of this homelab (client setup, service tasks, dotfiles). Those scripts are not in this repository yet.

TODO:

- [ ] Export the scripts that are still worth keeping, with secrets, hostnames, and home-directory paths removed
- [ ] Note which machine each one runs on (desktop, NAS, or either)
- [ ] Prefer `.env` or DSM variables for anything that would otherwise be hardcoded

The daily NAS backup script lives on the desktop as `/home/fr1v/bin/nas-backup.sh`. It is not checked in yet. [../docs/backups.md](../docs/backups.md).

## What is here

[`reapply-sshd-hardening.sh`](reapply-sshd-hardening.sh) re-applies key-only SSH on DSM 7 after an update rewrites `sshd_config`. It is documented in [../docs/ssh-hardening-dsm7.md](../docs/ssh-hardening-dsm7.md).

Cloning the repo does not install it, schedule it, or restart `sshd`. Run it on the NAS, as root, only after a key login has been proven from a second session.
