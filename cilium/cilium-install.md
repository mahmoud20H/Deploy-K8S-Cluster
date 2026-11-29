# Install Cilium with Helm

## Preconditions

- master1 has finished `kubeadm init`, and a privileged admin workstation has functioning `kubectl` and `helm` access.
- kubeadm `podSubnet` is configured and does not overlap node or service network ranges.
- All participating nodes can exchange UDP `8472` (VXLAN); verify Linux kernel requirements and firewall rules.
- Values in [`values.yaml`](values.yaml), especially `k8sServiceHost`, point to the **reserved** API VIP (selected `192.168.1.100:7443`).

## Installation

The OCI chart is pinned to a reviewed example version; review it against the current [compatibility table](https://docs.cilium.io/en/stable/network/kubernetes/requirements/) before running in your environment.

```bash
helm version
kubectl get nodes
helm show values oci://quay.io/cilium/charts/cilium --version 1.20.5 >/tmp/cilium-default-values.yaml
helm upgrade --install cilium oci://quay.io/cilium/charts/cilium \
  --version 1.20.5 \
  --namespace kube-system \
  -f cilium/values.yaml
```

Do not require `--wait` immediately on a one-node bootstrap if your two operator replicas cannot yet be scheduled. Join other control planes and workers, then wait for full readiness.

## Verify after all nodes join

```bash
kubectl -n kube-system rollout status daemonset/cilium --timeout=10m
kubectl -n kube-system get pods -o wide | grep cilium
kubectl -n kube-system get deployment cilium-operator
kubectl get nodes -o wide
kubectl get pods -A
# Optional after installing the Cilium CLI:
cilium status --wait
cilium connectivity test
```

## Safe update example

```bash
helm diff upgrade cilium oci://quay.io/cilium/charts/cilium --version 1.20.5 -n kube-system -f cilium/values.yaml
```

The `helm diff` command needs the **optional `helm-diff` plugin**; omit or replace with `helm template` if not installed. Do not change IPAM type or kube-proxy replacement mode on an active cluster casually. Follow the Cilium upgrade guide and have a rollback plan.