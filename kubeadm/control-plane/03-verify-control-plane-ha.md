# 03 — Verify the high-availability control plane

Run from a secured admin workstation with a valid kubeconfig. Do not expose `admin.conf` or `/etc/kubernetes/pki` in evidence.

```bash
kubectl cluster-info
kubectl get nodes -o wide
kubectl -n kube-system get pods -o wide | grep -E '(etcd-|kube-apiserver-|kube-controller-manager-|kube-scheduler-)'
kubectl --request-timeout=5s get --raw=/readyz
# From each CP host:
sudo systemctl status haproxy keepalived --no-pager
ip -br -4 addr
```

Expect exactly three control-plane nodes, three etcd members and **one** VIP owner. On other CPs, HAProxy can listen on `:7443` without owning the VIP.

### etcd voter quorum

| Voting members | Majority | Failures tolerated |
|---|---|---|
| 1 | 1 | 0 |
| 2 | 2 | 0 |
| **3** | **2** | **1** |
| 4 | 3 | 1 |
| 5 | 3 | 2 |

Three voters provide the same single-failure tolerance as four voters with less overhead. **Do not deliberately fail more than one CP in a three-voter lab unless you intend to test loss of quorum and have a recovery plan.**