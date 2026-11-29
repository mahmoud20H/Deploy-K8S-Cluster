# Common HA, VIP and bootstrap issues

## VIP unreachable

1. `ip -br addr` on **all three** CPs: exactly one should own the VIP.
2. `systemctl is-active haproxy keepalived` on each CP.
3. `ss -lntp | grep ':7443'` and `haproxy -c -f /etc/haproxy/haproxy.cfg`.
4. `journalctl -u keepalived --since '-10 min'` for VRRP state transitions and rejected scripts.
5. Ask the network team to confirm **IP protocol 112**, unicast peer addressing and MAC movement support.
6. Confirm nobody allocated the VIP to another service/host; do not solve by assigning the same VIP manually to multiple nodes.

## HAProxy running but no healthy backends

- Before `kubeadm init`, the API 6443 ports are down by design.
- After init, check `sudo ss -lntp | grep ':6443'`, `sudo crictl ps` (if cri-tools installed) or kubelet journal and control-plane static Pod logs.
- Backend TCP health alone is not equivalent to Kubernetes API readiness. Test `kubectl --request-timeout=5s get --raw=/readyz` through the VIP.

## Config reload fails

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo keepalived --config-test -f /etc/keepalived/keepalived.conf
sudo journalctl -u haproxy -u keepalived -n 80 --no-pager
```

## Nodes NotReady after `kubeadm init`

Expected until Cilium installs. Later, read [node readiness](node-notready.md) and [Cilium debug](cilium-debug.md).
