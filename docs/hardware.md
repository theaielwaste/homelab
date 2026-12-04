# Hardware

## This NAS

Recorded in this repo:

- **Model:** Synology DS218+
- **Volume:** 2-bay Synology Hybrid RAID (SHR), filesystem Btrfs
- **Workloads on the box:** Container Manager project `arr-compose`, SMB shares, backups, SSH, DSM firewall
- **Paths in that project:** configs at `/volume1/docker/appdata`; library and downloads on one share, `/volume1/data`
- **OS line:** DSM 7. The installed build number is a TODO.

## Published DS218+ specs

These are Synology's specs for the model, not a measurement of this unit. Memory can be expanded, so installed RAM is a TODO. Source: [DS218+ data sheet](https://global.download.synology.com/download/Document/Hardware/DataSheet/DiskStation/18-year/DS218+/enu/Synology_DS218_Plus_Data_Sheet_enu.pdf) and the [product spec (updated Oct 19, 2022)](https://global.download.synology.com/download/Document/Hardware/ProductSpec/DiskStation/18-year/DS218+/enu/Product_Spec_DS218+_enu.pdf).

| Item | Published spec |
| --- | --- |
| CPU | Intel Celeron J3355, 2 cores, 2.0 GHz base / 2.5 GHz burst, AES-NI |
| Memory | 2 GB DDR3L non-ECC SODIMM pre-installed, 2 slots, maximum 6 GB (2 GB + 4 GB) |
| Bays | 2, hot-swappable 3.5" or 2.5" SATA HDD/SSD |
| RAID | SHR, Basic, JBOD, RAID 0, RAID 1. This unit uses SHR. |
| Filesystem | Btrfs or ext4 internally. This unit uses Btrfs. |
| Network | 1 × 1GbE RJ-45 |
| Other ports | 3 × USB 3.0, 1 × eSATA |
| Transcoding | Hardware engine for H.264, H.265, MPEG-2, and VC-1, up to 4K at 30 fps (Synology's figure) |

Synology lists DSM 7.4 as the last upgradable DSM version for the DS218+ ([Synology KB](https://kb.synology.com/en-us/DSM/tutorial/What_is_the_last_upgradable_software_version_for_my_Synology_product)). That is the ceiling, not the build installed here.

## TODO

- [ ] DSM version and update channel (for example 7.2.x versus 7.4.x)
- [ ] Installed RAM (stock 2 GB or expanded, and the module if expanded)
- [ ] Disk models, capacities, and which bay is which
- [x] Second copy: a dated pull to the Windows desktop's `D:\NAS-Backup` drive, not a share on this NAS. [backups.md](backups.md).
- [ ] UPS, if any
- [ ] Whether Plex is set to use the hardware transcoding engine
