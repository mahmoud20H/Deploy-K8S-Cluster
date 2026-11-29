# 01 — Join worker nodes

Prepare each worker using scripts in [`prerequisites`](../../prerequisites/README.md). Ensure they reach API VIP port `7443` and all other nodes on Cilium VXLAN UDP `8472`.

On an existing control plane generate a worker join command privately:

```bash
sudo kubeadm token create --print-join-command
```

On **each** worker, run the printed command, optionally appending the CRI socket:

```bash
sudo kubeadm join 192.168.1.100:7443 \
  --token '<private-token>' \
  --discovery-token-ca-cert-hash 'sha256:<private-hash>' \
  --cri-socket unix:///run/containerd/containerd.sock
```

Check node readiness from your admin host:

```bash
kubectl get nodes -o wide
kubectl -n kube-system get daemonset cilium
kubectl -n kube-system get pods -o wide | grep cilium
```
