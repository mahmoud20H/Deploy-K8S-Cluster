# 01 — Bootstrap the first control plane (master1)

**Preconditions:** master1/master2/master3 have installed HAProxy and Keepalived; VIP is reachable; master1 has kubeadm, containerd, kubelet. VIP must be **owned by exactly one peer**. The configured VIP `192.168.1.100` is a specified address; verify it is reserved and unused before activation.

## 1. Validate

```bash
hostname -f
sudo kubeadm version -o short
sudo systemctl is-active containerd haproxy keepalived
ip -br -4 addr
nc -zvw2 192.168.1.100 7443       # TCP open; backend may NOT be ready yet
sudo kubeadm config validate --config kubeadm/kubeadm-init-config.yaml
```

The current kubeadm YAML sets `advertiseAddress: 192.168.1.10`, `nodeRegistration.name: master1`, and VIP `192.168.1.100:7443`. Verify these values and their cert SANs; reserve the VIP and confirm the selected Kubernetes patch version before running. Confirm no other process is listening on API server port `6443`.

## 2. Initialize

```bash
sudo kubeadm config images pull --config kubeadm/kubeadm-init-config.yaml
sudo kubeadm init --config kubeadm/kubeadm-init-config.yaml --upload-certs
```

The init output includes a secret join token and (with certificate upload) a short-lived certificate decryption key.
The tool might be temporarily unable to reach CoreDNS until CNI installation.

## 3. Set up admin access on master1

```bash
mkdir -p "$HOME/.kube"
sudo cp -i /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
chmod 0600 "$HOME/.kube/config"
kubectl cluster-info
kubectl get pods -A
```

## 4. Install Cilium before joining workers

Follow [Cilium installation](../../cilium/cilium-install.md). `kubectl get nodes` may show `NotReady` until Cilium is running, and HA operator replicas may not be fully scheduled until additional nodes join.

## 5. Next

Use [join additional control planes](02-join-additional-control-planes.md). Reference: [Kubernetes HA with kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/high-availability/).
