# 02 — Join master2 and master3

Install kubeadm/kubelet/containerd on master2, master3 first. HAProxy/Keepalived must be running locally and the VIP reachable. The control planes must reach each other's etcd ports 2379/2380 and API port 6443.


## On master2 and master3

Run the printed join command locally, adding the control-plane flag and the decryption key.

```bash
sudo kubeadm join 192.168.1.100:7443 \
  --token '<private-token>' \
  --discovery-token-ca-cert-hash 'sha256:<private-hash>' \
  --control-plane --certificate-key '<private-certificate-key>' \
  --cri-socket unix:///run/containerd/containerd.sock
```

Run on master2 **then** master3; verify each before proceeding. 
**Never rerun `kubeadm init`** on master2/master3. Confirm local kube-apiserver, etcd and controller static pods are started.

## Validate from master1/admin host

```bash
kubectl get nodes -o wide
kubectl -n kube-system get pods -o wide | grep -E 'etcd-|kube-apiserver-'
kubectl get --raw=/readyz?verbose
```

do not assume three `Running` pods imply a functioning quorum. Proceed to [worker joining](../worker/01-join-workers.md).
