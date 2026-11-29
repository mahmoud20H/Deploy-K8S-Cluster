# Troubleshooting runbooks

Always collect **minimal sanitized diagnostics**, preserving a private copy when debugging. Never upload `admin.conf`, join tokens, TLS keys or raw production logs to GitHub.

| Symptom | Runbook |
|---|---|
| `kubectl` times out or API VIP unreachable | [api-server-unreachable.md](api-server-unreachable.md) |
| VIP is missing or owned by multiple nodes | [common-issues.md](common-issues.md) |
| etcd cluster lacks majority | [etcd-quorum.md](etcd-quorum.md) |
| Worker `NotReady` or CNI not initialized | [node-notready.md](node-notready.md) |
| Cilium pods/connectivity failing | [cilium-debug.md](cilium-debug.md) |

General check:

```bash
kubectl get nodes -o wide
kubectl get pods -A -o wide
kubectl -n kube-system get events --sort-by=.lastTimestamp | tail -30
```
