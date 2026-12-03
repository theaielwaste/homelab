# Hardening SSH on DSM 7

SSH on the DS218+ is for administration from one desktop. The path is Tailscale or the LAN, then a key, then a DSM firewall rule that allows that desktop's address. The home router does not forward SSH.

DSM updates can replace `/etc/ssh/sshd_config` and turn password login back on. The last section is the check to run after every update. Cloning this repo does not change the NAS. Nothing here runs until you run it on the DS218+.

TODO: MagicDNS name of the NAS, the DSM user you SSH as, and the SSH port if it is not 22. Keep the desktop's real IP out of this public repo.

## Access model

| Control | Setting |
| --- | --- |
| Router | No port forward for TCP 22, for the DSM ports 5000 and 5001, or for container ports |
| Who may connect | One desktop IP in the DSM firewall |
| How that desktop logs in | SSH key only |
| Remote path | Tailscale (MagicDNS) or the same LAN as the NAS |

The firewall matches the source address DSM sees. A rule for the desktop's LAN address does not match that desktop's Tailscale address (`100.x`), and the reverse is also true. If you connect both ways, add two rules, one address each. Do not allow the whole `100.64.0.0/10` range. That range is every tailnet device, not one desktop.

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

[`scripts/reapply-sshd-hardening.sh`](../scripts/reapply-sshd-hardening.sh) sets these directives in `/etc/ssh/sshd_config`, tests the file with `sshd -t`, and restarts `sshd` only if the test passes:

| Directive | Value |
| --- | --- |
| `PubkeyAuthentication` | `yes` |
| `PasswordAuthentication` | `no` |
| `KbdInteractiveAuthentication` | `no` |
| `ChallengeResponseAuthentication` | `no`, if this `sshd` still accepts the keyword |
| `PermitRootLogin` | `no` |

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

## 5. Restrict the DSM firewall to one desktop IP

Do this from the desktop you just used, with a DSM browser session and a working SSH session both open.

**Control Panel → Security → Firewall.**

For each interface where the NAS accepts traffic (the LAN port, and a Tailscale interface if DSM lists one):

1. Edit rules.
2. Allow TCP on the SSH port from a single source IP, `<desktop-ip>`.
3. Allow the DSM UI ports you still use (TCP 5001, and 5000 if HTTP is on) from that same IP. A default-deny profile without this rule locks you out of the browser.
4. Set unmatched traffic to **deny**.
5. Apply, and confirm the session you already have still works.

Then check from a second device: SSH and the DSM UI should fail. Check from the desktop: both should work.

A rule on the LAN interface does not apply to other interfaces. TODO: list the firewall interfaces DSM shows on this DS218+ after Tailscale is installed, and record which profile is active.

Enable the firewall only after those allow rules exist. If the UI makes you enable it first, leave the unmatched action on allow, add the rules, confirm the desktop still connects, then switch the unmatched action to deny.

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

3. Re-open the firewall page and confirm the single-desktop rule and the deny action are still there. This page does not claim that updates reset firewall rules. Check anyway.
4. Confirm the router forward list is still empty.

`--check` prints the effective values (`sshd -T`) and exits non-zero if password login, keyboard-interactive login, or root login is enabled, or if public keys are disabled.

A boot-time task in **Control Panel → Task Scheduler** (Triggered Task → User-defined script → Boot-up, run as root) can call the script so a rewritten config does not sit there until the next manual login. That task is not created by cloning this repo. Add it only after `--check` and a second-session key login have both succeeded. A boot task that restarts `sshd` on a bad config is another way to lock yourself out.

## Verification checklist

- [ ] Router has no forward to the NAS, and UPnP is off
- [ ] Second session logged in with `PasswordAuthentication=no` before passwords were disabled
- [ ] `sshd -T` shows `passwordauthentication no`, `pubkeyauthentication yes`, and `permitrootlogin no`
- [ ] DSM firewall allows SSH and DSM only from the one desktop IP, on every interface that faces clients
- [ ] A second device is refused
- [ ] After the next DSM update, `--check` was run again

## TODO

- [ ] MagicDNS name, DSM user, and SSH port
- [ ] Desktop address used in the firewall (keep the address itself out of git)
- [ ] Firewall interfaces present on this NAS
- [ ] Whether a boot-time Task Scheduler job should call the re-apply script
- [ ] Exact log file this DSM build uses for `sshd`
