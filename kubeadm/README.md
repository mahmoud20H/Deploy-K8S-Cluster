# kubeadm HA — stacked etcd

Three control planes run one etcd voter each, creating a **3-member stacked etcd** cluster: quorum is `floor(3/2)+1 = 2`. A single etcd voter can be lost while the remaining two can still commit. Two lost voters cause loss of quorum even if an API server process is still running. Worker nodes do not participate in etcd voting.

## Bootstrap order

1. Confirm VIP and HAProxy are running on master1–master3; backends can initially be down.
2. Run the [master1 init](control-plane/01-bootstrap-first-control-plane.md) using [`kubeadm-init-config.yaml`](kubeadm-init-config.yaml) after adapting example IPs and Kubernetes patch.
3. Install [Cilium](../cilium/cilium-install.md) from a working `kubectl`/Helm admin context. CNI installation may be incomplete until nodes join.
4. Join master2 and master3 with the **control-plane** flag, including the temporary certificate key.
5. Join workers using the worker command, then verify Cilium, nodes and etcd.

## Reference config design

- `controlPlaneEndpoint: "192.168.1.100:7443"` — single kubeadm API endpoint for all nodes.
- `localAPIEndpoint.advertiseAddress: "192.168.1.10"` — **only master1**'s own underlay IP at initialization.
- `apiServer.certSANs: ["192.168.1.100"]` — include the VIP on the API certificate.
- `networking.podSubnet: "10.244.0.0/16"` — assign node Pod CIDRs to match Cilium `ipam.mode=kubernetes`.
- `networking.serviceSubnet: "10.96.0.0/12"` — Kubernetes service prefix.
- The sample leaves kube-proxy enabled: Cilium `kubeProxyReplacement: false`.

Do not publish bootstrap tokens, certificate-upload keys or `admin.conf`. See [Kubernetes HA guidance](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/).
