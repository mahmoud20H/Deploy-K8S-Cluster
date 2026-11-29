# Cilium CNI — kubeadm lab

**Example:** Cilium `1.20.5`, Kubernetes `1.36`, overlay VXLAN, Kubernetes-assigned Pod CIDRs, and **kube-proxy retained**. This repo is intentionally *not* a kube-proxy-free installation. Cilium's Linux kernel and Kubernetes compatibility requirements must be confirmed for your hosts before deployment.

- `kubeProxyReplacement: false` — kube-proxy stays installed by kubeadm and handles service proxying.
- `ipam.mode: kubernetes` — Cilium uses PodCIDRs assigned to Nodes; requires `ClusterConfiguration.networking.podSubnet` in kubeadm.
- `routingMode: tunnel` and `tunnelProtocol: vxlan` — inter-node pod packets are carried by UDP 8472.
- `operator.replicas: 2` — two operator pods once enough schedulable nodes are available; control-plane nodes can be tainted.
- `k8sServiceHost`/`k8sServicePort` — explicitly points agents to the VIP, useful at bootstrap.

Read [installation](cilium-install.md).

## Network flow

```mermaid
flowchart LR
  P1[Pod on Worker 1] --> E1[Cilium eBPF datapath]
  E1 --> T1[VXLAN UDP 8472]
  T1 --> E2[Cilium eBPF on Worker 2]
  E2 --> P2[Pod on Worker 2]
  K[kube-proxy enabled] -. Service IP routing .- E1
```

[Full network diagram](../diagrams/network-cilium.svg).

References: [Cilium kubeadm](https://docs.cilium.io/en/stable/installation/k8s-install-kubeadm/), [Helm installation](https://docs.cilium.io/en/stable/installation/k8s-install-helm/) and [system requirements](https://docs.cilium.io/en/stable/operations/system_requirements/).
