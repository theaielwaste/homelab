# Backups

The second copy of this homelab is a dated pull from the NAS onto the Windows desktop's D: drive. SHR on the NAS is still not a backup.

## What runs

A Windows Scheduled Task named **NAS Backup** runs daily at 03:00 America/Chicago, and as soon as the PC is available after a missed start. It starts WSL (Ubuntu-26.04, user `fr1v`) and runs `/home/fr1v/bin/nas-backup.sh`. The destination is `D:\NAS-Backup` (`/mnt/d/NAS-Backup` in WSL). The task is limited to eight hours. The script never writes to C: and never deletes anything on the NAS.

Synology's setuid `/usr/bin/rsync` rejects rsync-over-SSH (`user has disabled/expired`), so the script streams `sudo tar` over SSH (`aielwaste@192.168.4.4`) and extracts it locally. If hardlinks work on `/mnt/d`, it keeps dated daily snapshots and seeds each new day with `cp -al` from `latest`. Retention is 14 daily snapshots. If hardlinks are not available, it would use a single `current` mirror plus four weekly `appdata` tar.gz archives instead. On 3–4 December 2026, hardlinks were detected as working, so the snapshot mode is the one in use.

## What is included

| Source on the NAS | Destination | Excludes |
| --- | --- | --- |
| `/volume1/docker` | `docker/` | `#recycle`, `@eaDir`, `@tmp`, `audiobookshelf/metadata/cache` |
| `/volume1/homes` | `homes/` | `#recycle`, `@eaDir`, `.cache`, `linuxbrew` |
| `/volume1/data/custfromhell-temp` | `data/custfromhell-temp/` | `#recycle`, `@eaDir` |
| `/volume1/web` | `web/` | `#recycle`, `@eaDir` |

The media library and download trees under `/volume1/data` are not part of this job, except for the clips temp directory. Those files are treated as replaceable.

Live container config is copied while the apps are running. Databases can change mid-read (the NAS tar treats a "file changed as we read it" exit as success). A consistent copy of Sonarr, Radarr, or Plex would need those containers stopped briefly during the copy. Plex's database also uses a custom tokenizer, so a stock `sqlite3` integrity check is not a useful test of that file.

## Current status (4 December 2026)

- The task exists, is enabled, and is scheduled for 03:00 America/Chicago.
- One snapshot directory is present: `2026-12-03`. `latest` points at it. That tree was about 51 GB after the evening pulls on 3 December 2026.
- That snapshot is not a clean, completed run. An earlier extract of `docker/` was interrupted; a later run that evening skipped `docker` (`NAS_BACKUP_SKIP`) and copied `homes`, clips temp, and `web`, then lost the NAS during the source-count verify (`No route to host`).
- The first scheduled run, at 03:00 on 4 December 2026, failed. `cp -al` could not seed `2026-12-04` from the `latest` symlink (`Is a directory`). The task result was `1`. `latest` still points at `2026-12-03`.
- No restore test is recorded.

The backup script itself is not in this repository. It lives on the desktop as `/home/fr1v/bin/nas-backup.sh`.

## What is still open

- [ ] Fix the daily snapshot seed from the `latest` symlink so the 03:00 job completes
- [ ] Confirm a full run that copies `docker/`, `homes/`, clips temp, and `web` without skipping trees
- [ ] Date of the first fully successful scheduled job
- [ ] Date of the last restore test, and what was restored
- [ ] Whether any other DSM-side job (Hyper Backup, snapshots) also runs. None is recorded here.

## SHR is not a backup

SHR on two disks can survive one disk failure. It cannot survive a deleted library, a bad import, ransomware, or a dead NAS. Btrfs on DSM can take shared-folder snapshots. Snapshots on the same volume are still one box. This desktop pull is the second copy that is written down in git.

## Related

Deploying the Compose template does not back anything up, and `docker compose down` without `-v` leaves named and bind-mounted data in place. See [deploy.md](deploy.md).
