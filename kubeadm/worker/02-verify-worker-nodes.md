# 02 — Verify worker readiness and scheduling

```bash
kubectl get nodes -o wide
kubectl describe node worker1
kubectl -n kube-system get daemonset cilium -o wide
kubectl get pods -A -o wide
```

All five workers should eventually be Ready. The initial kube-system pods can start before all Cilium operator replicas become available. Confirm CoreDNS resolves services and a sample app receives Pod IPs.

```bash
kubectl get pods -n ha-demo -o wide
kubectl get svc -n ha-demo
kubectl get deploy -n ha-demo
```

**Node failure caveat:** kube-controller-manager detection, Pod `NoExecute` tolerations, replica count, spare capacity and storage bindings control workload rescheduling. A failing node is **not** guaranteed to trigger immediate failover of every Pod. A singleton can cause downtime.
