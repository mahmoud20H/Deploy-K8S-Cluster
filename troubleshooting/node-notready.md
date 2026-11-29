# Troubleshoot worker NodeNotReady

```bash
kubectl describe node worker1
kubectl get events -A --sort-by=.lastTimestamp | tail -50
kubectl -n kube-system get pods -o wide | grep -E '(cilium|kube-proxy|coredns)'
# On the affected worker:
sudo journalctl -u kubelet -n 100 --no-pager
sudo systemctl status containerd kubelet --no-pager
sudo ip -br addr
sudo sysctl net.ipv4.ip_forward
```

Check CRI service, image pulls, disk/memory pressure, Kubernetes version skew, PodCIDR assignment (`kubectl get node ... -o yaml`) and whether Cilium can access the API VIP. A fresh node before CNI installation being NotReady is usually expected.

If you need to isolate a healthy worker:

```bash
kubectl cordon worker1
# Drain can be disruptive to production; understand PDB, DaemonSets, emptyDir first.
# kubectl drain worker1 --ignore-daemonsets --delete-emptydir-data
# kubectl uncordon worker1
```