# Cilium networking troubleshooting

```bash
kubectl -n kube-system get daemonset cilium -o wide
kubectl -n kube-system get deployment cilium-operator
kubectl -n kube-system get pods -o wide | grep cilium
kubectl -n kube-system logs daemonset/cilium --tail=100
kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"  "}{.spec.podCIDR}{"\n"}{end}'
helm -n kube-system get values cilium
# Optional: cilium status --wait && cilium connectivity test
```

## Common causes

1. **No PodCIDR:** kubeadm `networking.podSubnet` missing or Controller Manager not assigning node CIDRs while `ipam.mode=kubernetes` is selected.
2. **No overlay traffic:** blocked **UDP 8472** between *all* nodes (or MTU too high). Test routes and firewalls.
3. **No API connectivity:** incorrect `k8sServiceHost` / VIP / API port or SSL issues.
4. **kube-proxy mismatch:** this lab keeps kube-proxy and sets `kubeProxyReplacement: false`; do not delete kube-proxy without a planned migration.
5. **Kernel limitations:** missing BPF features, incompatible OS or unsupported kernel; review Cilium system requirements.
6. **Network CIDR collisions:** Pod CIDR conflicts with underlay, VPN or service CIDRs.

Cilium docs: https://docs.cilium.io/en/stable/operations/troubleshooting/
