# Highly Available Kubernetes Cluster — kubeadm · HAProxy · Keepalived · Cilium · Helm

**stacked-etcd Kubernetes** cluster using **three control-plane nodes and five workers**. 
The Kubernetes API is exposed through a movable virtual IP (Keepalived / VRRP) and HAProxy. 
Cilium provides VXLAN overlay networking; Helm manages cluster add-ons and a sample workload.

## Architecture

![HA Kubernetes architecture](diagrams/ha-architecture.svg)

- **Keepalived:** one elected control-plane node owns `192.0.2.10` at any instant under normal operation (requires VRRP peer connectivity). The VIP *moves* when its owner fails; traffic does not fan out from the VIP to all Keepalived peers.
- **HAProxy:** each control plane runs a TCP proxy listening on `:7443`; only the current VIP owner receives traffic addressed to the VIP, then proxies to healthy Kubernetes API backends on `:6443`.
- **kubeadm / stacked etcd:** each control plane hosts kube-apiserver, scheduler, controller-manager and an etcd voting member. Three etcd voters require quorum **2** and tolerate **one voter failure**, not two.
- **Cilium:** eBPF networking for pods, using **VXLAN over UDP 8472** in this reference configuration. `kubeProxyReplacement: false` intentionally retains kube-proxy.

### Reference topology — replace all addresses before use

| Node | Example management IP | Components |
|---|---|---|
| `cp1-lab` | `192.0.2.11` | Control plane, etcd, HAProxy, Keepalived |
| `cp2-lab` | `192.0.2.12` | Control plane, etcd, HAProxy, Keepalived |
| `cp3-lab` | `192.0.2.13` | Control plane, etcd, HAProxy, Keepalived |
| `worker1-lab` | `192.0.2.21` | kubelet, containerd, Cilium, kube-proxy |
| `worker2-lab` | `192.0.2.22` | kubelet, containerd, Cilium, kube-proxy |
| `worker3-lab` | `192.0.2.23` | kubelet, containerd, Cilium, kube-proxy |
| `worker4-lab` | `192.0.2.24` | kubelet, containerd, Cilium, kube-proxy |
| `worker5-lab` | `192.0.2.25` | kubelet, containerd, Cilium, kube-proxy |
| **API VIP** | **`192.0.2.10:7443`** | VRRP floating endpoint for kubectl, kubelets and API clients |

**Example CIDRs:** Pods `10.244.0.0/16`, Services `10.96.0.0/12`.

### API and node networking

![API network map](diagrams/network-api.svg)

![Cilium pod network map](diagrams/network-cilium.svg)

[Diagram sources and explanations](diagrams/README.md) · [VRRP failover flow](diagrams/failover-flow.md)

## Tested software / assumptions

- **Example Kubernetes minor:** `v1.36` from `pkgs.k8s.io`; `kubeadm` config uses `v1.36.0` as an example. Select and verify a matching supported patch version before installation.
- **Example Cilium:** chart version `1.20.5` (pin reviewed on 2026-11-22); check the [Cilium compatibility matrix](https://docs.cilium.io/en/stable/network/kubernetes/requirements/) before upgrading.
- **Helm:** supported Helm CLI with OCI chart support. Use maintained Helm versions and verify installed `helm version`.
- **OS:** Ubuntu Server 22.04/24.04-like apt-based lab machines, systemd and containerd. For RHEL/Rocky adapt the package preparation; do not run apt scripts on RHEL.
- **Networking:** a single L2 subnet suitable for the VIP and unicast VRRP. If the network does not permit VIP ownership or IP protocol 112, use a supported network/load-balancer design instead.

## Deployment quick start

> All snippets below must be adapted to your network before running. This is an **operator-run guide**: scripts are not invoked automatically by cloning.

1. **Inventory / prereqs:** Review [network matrix](prerequisites/time-sync-firewall-ports.md), reserve an *unused* VIP, confirm interface names, all peer IPs and required firewall rules. Check [prerequisites/README.md](prerequisites/README.md).
2. **Prepare all eight nodes:** On each Ubuntu node, `sudo bash prerequisites/host-preparation.sh`, then `sudo bash prerequisites/install-containerd.sh`, then `sudo K8S_MINOR=v1.36 bash prerequisites/install-kubernetes.sh` (copy the repository or scripts onto each host). Review results of `sudo bash prerequisites/preflight.sh`.
3. **Configure the API entrypoint:** On `cp1`/`cp2`/`cp3`, adapt and deploy [`haproxy/haproxy.cfg`](haproxy/haproxy.cfg) and their matching Keepalived configs. Both services must be installed, enabled and running on all three control planes **before kubeadm init**. Test VIP ownership and reachability: [HAProxy](haproxy/README.md), [Keepalived](keepalived/README.md).
4. **Initialize CP1:** Edit [`kubeadm/kubeadm-init-config.yaml`](kubeadm/kubeadm-init-config.yaml), especially its IP and Kubernetes patch. Run `sudo kubeadm init --config kubeadm/kubeadm-init-config.yaml --upload-certs`, then configure your admin kubeconfig. Full instructions: [first control plane](kubeadm/control-plane/01-bootstrap-first-control-plane.md).
5. **Install Cilium after CP1 exists:** Run Helm install according to [cilium/cilium-install.md](cilium/cilium-install.md) with the reviewed [`values.yaml`](cilium/values.yaml). Nodes may show `NotReady` before CNI is operational; this is expected during bootstrap.
6. **Join CP2 and CP3:** Follow [control-plane join](kubeadm/control-plane/02-join-additional-control-planes.md). Never commit tokens, certificate keys or kubeconfigs. Verify all three etcd voters.
7. **Join the five workers:** Follow [worker join](kubeadm/worker/01-join-workers.md). Verify Cilium agents, node readiness and services.
8. **Verify HA / workloads:** Use [control-plane checks](kubeadm/control-plane/03-verify-control-plane-ha.md), [worker checks](kubeadm/worker/02-verify-worker-nodes.md) and the [sample Helm chart](helm/README.md).

**Important:** If API server certificate SANs or kubeadm's `controlPlaneEndpoint` are wrong, Cilium or `kubectl` may fail even when the VIP responds. The VIP must be unused and reachable from *every* node.
    
## Documentation

| Folder | Contains |
|---|---|
| [`diagrams/`](diagrams/README.md) | diagrams, architecture, API flow, pod overlay, failover |
| [`prerequisites/`](prerequisites/README.md) | Node preparation, containerd, Kubernetes apt repository, preflight, network/firewall matrix |
| [`haproxy/`](haproxy/README.md) | TCP 7443 → kube-apiserver 6443 configuration and checks |
| [`keepalived/`](keepalived/README.md) | Unicast VRRP peers, VIP election, health tracking, checks |
| [`kubeadm/`](kubeadm/README.md) | HA bootstrap config, secure joins, stacked etcd quorum |
| [`cilium/`](cilium/README.md) | Helm chart installation, kube-proxy mode, VXLAN and troubleshooting |
| [`helm/`](helm/README.md) | Helm install guidance and a runnable sample chart |
| [`troubleshooting/`](troubleshooting/README.md) | Common API, VIP, etcd, worker and Cilium failures |

## Operational security / limitations

- Stacked etcd HA improves availability but **does not replace etcd snapshots, restores, monitoring, certificate rotation or disaster recovery**.
- **HAProxy's sample backend check is TCP-level**, not a guarantee of apiserver readiness. Consider an approved TLS `/readyz` check for production and test it before deploying.
- **VIP failover is not instantaneous**; short API interruptions are possible. Existing running pods may keep serving during API interruptions, but control-plane writes and scheduling can be affected.
- **One worker loss does not guarantee instant rescheduling**; node detection, taints, pod tolerations, spare capacity, PVC constraints and PDBs matter.
- This demo does not install a cloud-controller, external load-balancer, storage CSI, ingress controller or external etcd. They are separate decisions.

## Sources

- [Kubernetes: HA kubeadm clusters](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/)
- [Kubernetes: Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Kubernetes: Container runtimes](https://kubernetes.io/docs/setup/production-environment/container-runtimes/)
- [Kubernetes: Ports and protocols](https://kubernetes.io/docs/reference/networking/ports-and-protocols/)
- [Cilium: kubeadm installation](https://docs.cilium.io/en/stable/installation/k8s-install-kubeadm/)
- [Cilium: Kubernetes compatibility](https://docs.cilium.io/en/stable/network/kubernetes/requirements/)
- [Cilium: Helm installation](https://docs.cilium.io/en/stable/installation/k8s-install-helm/)
