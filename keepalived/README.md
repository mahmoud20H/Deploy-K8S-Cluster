# Keepalived — unicast VRRP floating API VIP

Keepalived is installed on **master1, master2, master3**. Each host has its own `keepalived-masterN.conf` and must see the other two through **IP protocol 112**. The templates assume interface `ens160`, which you **must** replace with the actual host NIC from `ip -br addr`.

- VIP (specified; confirm network reservation): `192.168.1.100/24`.
- VRRP ID (example): `60` — select one not already in use on this subnet.
- master1 priority `150`, master2 `140`, master3 `130`; all configured `state BACKUP` so they elect according to health/priority.
- `track_script` uses `weight 0` so a failing local HAProxy health script causes the local VRRP instance to enter FAULT and release the VIP (after configured consecutive failures).

## Deployment (run on every control plane)

```bash
sudo apt-get update && sudo apt-get install -y keepalived
sudo install -o root -g root -m 0755 keepalived/check_haproxy.sh /usr/local/sbin/check_haproxy.sh
# On master1 only — use master2 or master3 config respectively on other hosts:
sudo install -o root -g root -m 0600 keepalived/keepalived-master1.conf /etc/keepalived/keepalived.conf
sudo keepalived --config-test -f /etc/keepalived/keepalived.conf
sudo systemctl enable --now keepalived
sudo systemctl restart keepalived
sudo systemctl status keepalived --no-pager
```

**Confirm that VIP `192.168.1.100` is reserved and `ens160` is the correct network interface. Start HAProxy first**, then Keepalived on each node. After peer election, confirm exactly one VIP owner:

```bash
ip -4 addr show dev ens160 | grep 192.168.1.100 || true
sudo journalctl -u keepalived -n 50 --no-pager
# Check on ALL THREE nodes; never accept simultaneous VIP owners.
```