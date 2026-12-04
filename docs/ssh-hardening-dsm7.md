# Hardening SSH on DSM 7

SSH on the DS218+ is for administration from one desktop on the LAN, then a key, then a DSM firewall rule that allows that desktop's address. The home router does not forward SSH. TODO: a path from outside the LAN. Tailscale used to be that path. This NAS does not run it now. It is still an option if you want one.

DSM updates can replace `/etc/ssh/sshd_config` and turn password login back on. The last section is the check to run after every update. Cloning this repo does not change the NAS. Nothing here runs until you run it on the DS218+.

The DSM user is **aielwaste**. SSH listens on port **22**. Keep the desktop's real IP out of this public repo.

## Access model

| Control | Setting |
| --- | --- |
| Router | No port forward for TCP 22, for the DSM ports 5000 and 5001, or for container ports |
| Firewall profile | All interfaces |
| SSH | Allow from the one desktop IP, then deny SSH from all |
| Everything except SSH | Allowed by the default policy |
| How that desktop logs in | SSH key only |
| Remote path | LAN from one desktop. TODO: path from outside the LAN |

The allow rule matches the source address DSM sees. This NAS used Tailscale. It does not now. If you use Tailscale, a rule for the desktop's LAN address does not match that desktop's Tailscale address (`100.x`). Allow that second address above the deny, and nothing else. Do not allow the whole `100.64.0.0/10` range. The desktop address stays out of this repo.

TODO: write down, in a private note, which address is in the rule. If the desktop uses DHCP, give it a reservation so the rule does not go stale.

## 1. Confirm the router is closed

On the home router, the forward list should not contain the NAS. Turn off UPnP (and NAT-PMP, if the router has it) so qBittorrent cannot open a port on its own. TODO: confirm qBittorrent's UPnP setting is off, and record the router model if you want it in this doc.

QuickConnect and Synology DDNS are separate from SSH. TODO: record whether each is enabled.

## 2. Use an admin user you created

DSM 7 disables the built-in `admin` account. Create your own administrator and use that for SSH. Leave root login disabled. This guide never asks you to SSH as root.

Turn on the user home service so the key has a stable path:

**Control Panel → User & Group → Advanced → User Home → Enable user home service.**

Homes on DSM are under `/var/services/homes/<user>`. TODO: confirm that path on this NAS if a key is ignored.

Enable the SSH service itself:

**Control Panel → Terminal & SNMP → Enable SSH service.**

The port stays at 22 unless you have a reason to change it. A different port is not the control that matters here. The firewall and the key are. TODO: record the port if you change it, and use that port in the firewall rule.

## 3. Install a key and prove it works

On the desktop (the machine that will be allowed through the firewall):

```bash
ssh-keygen -t ed25519 -a 100 -f ~/.ssh/id_ed25519 -C "desktop-to-ds218"
```

While password login still works, install the public key as the DSM user, not as root:

```bash
ssh USER@NAS 'mkdir -p ~/.ssh && chmod 700 ~/.ssh'
cat ~/.ssh/id_ed25519.pub | ssh USER@NAS 'cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'
```

On the NAS, as that user:

```bash
ls -ld ~ ~/.ssh ~/.ssh/authorized_keys
```

You want the directory at mode `700` and the file at mode `600`, both owned by the DSM user. If either is group-writable, or owned by root, `sshd` ignores the key.

Open a second terminal on the desktop and force key authentication:

```bash
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no USER@NAS
```

Leave the first session open. Do not turn off passwords until this second session gets a shell.

If the key is refused, check Log Center, or:

```bash
sudo grep sshd /var/log/messages
```

TODO: confirm which log this DSM build actually writes SSH failures to.

## 4. Turn off password authentication

DSM 7's OpenSSH accepts `ChallengeResponseAuthentication` and does not recognize `KbdInteractiveAuthentication`. Do not add that second keyword. `sshd -t` fails on it.

Edit the live file with `sudo -e` (it is `sudoedit`, so the editor does not run as a root shell against a partial write):

```bash
sudo -e /etc/ssh/sshd_config
sudo /usr/bin/sshd -t
```

Set these directives. Leave any existing `KbdInteractiveAuthentication` line out:

| Directive | Value |
| --- | --- |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `ChallengeResponseAuthentication` | `no` |
| `PermitRootLogin` | `no` |

[`scripts/reapply-sshd-hardening.sh`](../scripts/reapply-sshd-hardening.sh) writes the same four directives, deletes a leftover `KbdInteractiveAuthentication` line, and runs `/usr/bin/sshd -t` before it restarts `sshd`. If the test fails, it puts the previous file back.

Copy the script to the NAS (or run it from a clone) and execute:

```bash
sudo ./scripts/reapply-sshd-hardening.sh --check
sudo ./scripts/reapply-sshd-hardening.sh
```

The apply step looks for a public key under `/var/services/homes/*/.ssh/authorized_keys` and stops if it cannot find one. After you have already logged in with a key and the home path is different, re-run with `I_CONFIRMED_KEY_LOGIN=1`. That flag is for a nonstandard home path, not a substitute for the login test in section 3.

Then, from a third terminal, again:

```bash
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no USER@NAS
```

A normal `ssh USER@NAS` should no longer offer a password. The sessions you already have stay up across the restart, which is why you open the test session before you close the old one.

The script does not change the firewall and it does not touch the router.

## 5. Firewall: SSH only from one desktop

Do this from the desktop you just used, with a DSM browser session and a working SSH session both open.

**Control Panel → Security → Firewall.** Profile: **All interfaces.**

Order matters. First match wins:

1. Allow SSH (TCP, the SSH port) from the one desktop IP.
2. Deny SSH from all.
3. Leave the default policy at **allow**, so DSM, SMB, and the container ports are unchanged.

Do not switch the profile to deny-all. The restriction is the SSH deny rule, not a locked-down default.

Apply, and confirm the session you already have still works. From the desktop, SSH and DSM both work. From a second device, SSH is refused and DSM still answers.

The desktop address is not written in this repo. If that desktop uses DHCP, reserve the address so the allow rule does not go stale. A LAN allow rule does not match a Tailscale source address. This NAS does not use Tailscale now. If you add it, put that desktop's Tailscale address in as a second allow, above the deny, and do not allow the whole `100.64.0.0/10` range.

If you do lock yourself out: use another session that is already open, or Synology's short hardware reset (Mode 1, about four seconds, one beep), which restores network and admin access and does not delete volumes. Read [Synology's current reset article](https://kb.synology.com/en-global/DSM/tutorial/How_to_reset_my_Synology_NAS) before you hold the button. Do not use the longer reset that reinstalls DSM.

## 6. DSM updates reset `sshd_config`

A DSM update can replace `/etc/ssh/sshd_config`. Password login comes back with no error in the update dialog. The same can happen after changes under **Control Panel → Terminal & SNMP**. The packaged default file is often `/etc.defaults/ssh/sshd_config`. TODO: confirm that path on this NAS. Editing the defaults file is not sufficient on its own. The file `sshd` is actually using is the one that matters, and an update can copy over it again.

After every DSM update:

1. From the desktop, `ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no USER@NAS`.
2. If that suddenly prompts for a password, passwords are on again. Your key in `authorized_keys` should still be there. Re-apply:

   ```bash
   sudo ./scripts/reapply-sshd-hardening.sh --check
   sudo ./scripts/reapply-sshd-hardening.sh
   ```

3. Re-open the firewall page and confirm the All-interfaces profile still allows SSH from the desktop, denies SSH from everyone else, and allows the rest by default. This page does not claim that updates reset firewall rules. Check anyway.
4. Confirm the router forward list is still empty.

`--check` prints the effective values (`/usr/bin/sshd -T`) and exits non-zero if password login, challenge-response login, or root login is enabled, or if public keys are disabled.

A boot-time task in **Control Panel → Task Scheduler** (Triggered Task → User-defined script → Boot-up, run as root) can call the script so a rewritten config does not sit there until the next manual login. That task is not created by cloning this repo. Add it only after `--check` and a second-session key login have both succeeded. A boot task that restarts `sshd` on a bad config is another way to lock yourself out.

## Current state (4 December 2026)

From `sshd -T` and `/etc/ssh/sshd_config` on the NAS:

| Directive | Effective value |
| --- | --- |
| Port | 22 (`Port` is commented in the file, so the default applies) |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `ChallengeResponseAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` (no line in the file; this is the default `sshd -T` reports) |
| `PermitRootLogin` | `without-password` |

`PermitRootLogin no` is present in `sshd_config` only as a commented line, so OpenSSH falls back to `without-password` (root may log in with a key, not a password). The re-apply script in this repo would set that directive to `no`. The firewall rule was not re-checked here, because it contains the desktop address.

Key-only login as `aielwaste` from the desktop, through WSL, works.

## Verification checklist

- [ ] Router has no forward to the NAS, and UPnP is off
- [ ] Second session logged in with `PasswordAuthentication=no` before passwords were disabled
- [ ] `sudo /usr/bin/sshd -T` shows `passwordauthentication no`, `challengeresponseauthentication no`, `pubkeyauthentication yes`, and `permitrootlogin no`
- [ ] No `KbdInteractiveAuthentication` line in `/etc/ssh/sshd_config`
- [ ] Firewall profile is All interfaces: allow SSH from the desktop, deny SSH from all, everything else allowed
- [ ] A second device is refused for SSH, and can still open DSM
- [ ] After the next DSM update, `--check` was run again

## TODO

- [ ] How SSH is reached from outside the LAN
- [ ] Desktop address used in the allow rule (keep it out of git)
- [ ] Set `PermitRootLogin no` (or decide that `without-password` is intended) and confirm it survives the next DSM update
- [ ] Whether a boot-time Task Scheduler job should call the re-apply script
- [ ] Exact log file this DSM build uses for `sshd`
