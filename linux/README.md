# Linux Administration Practice

Exercises on a disposable Ubuntu Server VM with a NAT adapter.

**Status:** Completed on Ubuntu Server 26.04.1 LTS. Commands were run over SSH from the host (OpenSSH server installed; VirtualBox NAT port forwarding `127.0.0.1:2222` to guest port 22).
Commands that use `sudo` change the system; run them only in this VM.

## 1. Users and groups
```bash
sudo groupadd support
sudo adduser labuser
sudo usermod -aG support labuser
id labuser
```
Notes: `labuser` was created and added to `support` (`id` shows `1001(support)`).

## 2. File and directory permissions
```bash
sudo mkdir -p /srv/support
sudo chown root:support /srv/support
sudo chmod 2770 /srv/support
ls -ld /srv/support
sudo -u labuser touch /srv/support/test.txt   # should succeed
sudo -u nobody ls /srv/support                # should be denied
```
Notes: `/srv/support` shows `drwxrws---` owned by `root:support`. `labuser` created a file; `nobody` got `Permission denied`.

## 3. Services (systemctl)
Uses `cron`, so remote access is not affected.
```bash
systemctl status cron
sudo systemctl stop cron
systemctl is-active cron
sudo systemctl start cron
systemctl is-enabled cron
```
Notes: `cron` was `inactive` after stop, `active` after start, and `enabled`. The first pasted command failed because the terminal added paste control characters (`[200~`); typing it again worked.

## 4. Processes and resources
```bash
ps aux --sort=-%mem | head
top          # press q to exit
free -h
df -h
uptime
```
Notes: Memory 1.6 GiB with 410 MiB used; root filesystem 51% used; load average near zero. Largest memory users included `fwupd` and `snapd`.

## 5. System logs
```bash
journalctl -u cron --since today
journalctl -p err -b
sudo tail -n 30 /var/log/auth.log   # if the file exists
```
Notes: The journal shows `cron` stopped and started during exercise 3. Boot errors came from the virtual graphics driver (`vmwgfx`) and a kernel memory reservation message. `auth.log` records each `sudo` command.

## 6. Networking
```bash
ip address
ip route
ss -tuln
ping -c 4 127.0.0.1
resolvectl status
```
Notes: Address `10.0.2.15/24`, default gateway `10.0.2.2`, DNS `10.0.2.3`; SSH listening on port 22; ping to loopback had 0% packet loss.

## Results and screenshots
These results are separate from the Windows lab.

- Ubuntu Server version used: 26.04.1 LTS
- Date: 28 November 2026 (UTC)
- Results: all six exercises completed.

### Exercises 1–2

![Exercises 1–2](screenshots/01-users-permissions.jpg)

### Exercise 3

![Exercise 3](screenshots/02-services.jpg)

### Exercise 4

![Exercise 4](screenshots/03-resources.jpg)

### Exercise 4: top

![Exercise 4: top](screenshots/04-top.jpg)

### Exercise 5

![Exercise 5](screenshots/05-logs.jpg)

### Exercise 6

![Exercise 6](screenshots/06-network.jpg)

### Exercise 6: ping and DNS

![Exercise 6: ping and DNS](screenshots/07-ping-dns.jpg)
