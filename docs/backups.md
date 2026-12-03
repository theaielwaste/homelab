# Backups

The DS218+ runs backups. This repo does not yet name the app, the schedule, or the destination. The notes below separate what is known from what still has to be written down.

## What is known

- Storage is a **2-bay SHR** volume on **Btrfs**.
- DSM is used for backup tasks, along with SMB and Docker.
- Container config is under `/volume1/docker/appdata`. The library and downloads are the single share `/volume1/data`. The backup job that copies those shares is still unnamed in git.

## SHR is not a backup

SHR on two disks can survive one disk failure. It cannot survive a deleted library, a bad import, ransomware, or a dead NAS. Btrfs on DSM can take shared-folder snapshots. Snapshots on the same volume are still one box. A backup for this homelab needs a second copy somewhere else.

Nothing in git says that a snapshot schedule or an offsite job is already configured. TODO: write down what actually runs.

## What a complete note should cover

Fill these in from DSM. Do not paste credentials or bucket secrets into the repo.

- [ ] Tool (Hyper Backup, USB copy, Cloud Sync, Snapshot Replication, rsync, or whatever is actually scheduled)
- [ ] What is included: shared folders, Docker config directories, the Container Manager project, DSM system configuration
- [ ] Schedule and retention
- [ ] Where the second copy lives (another disk, another site). Name the kind of target, not the password.
- [ ] How Pi-hole, Plex, and the *arr configs are restored (they are files on disk plus, for Plex, a server claim)
- [ ] Date of the last successful job
- [ ] Date of the last restore test, and what was restored

## Related

Deploying the Compose template does not back anything up, and `docker compose down` without `-v` leaves named and bind-mounted data in place. See [deploy.md](deploy.md).
