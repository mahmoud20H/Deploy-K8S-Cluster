# etcd quorum and health

In this **stacked etcd topology** there are three etcd voters on master1/master2/master3. Quorum = `floor(3/2) + 1 = 2`. One failed member is tolerated; losing a second stops writes and can affect recovery/control-plane actions.

```bash
kubectl -n kube-system get pods -o wide | grep '^etcd-'
kubectl get nodes -o wide
kubectl --request-timeout=5s get --raw=/readyz?verbose
```

To query etcd, run **locally on a CP with approved root access** and its real static Pod certificates.

```bash
sudo kubectl -n kube-system exec etcd-master1 -- \
  etcdctl --endpoints=https://127.0.0.1:2379 \
    --cacert=/etc/kubernetes/pki/etcd/ca.crt \
    --cert=/etc/kubernetes/pki/etcd/server.crt \
    --key=/etc/kubernetes/pki/etcd/server.key endpoint health
```

**Note:** Certificate file paths and hostnames must match your real cluster. `etcdctl` inside a pod generally needs correct ETCDCTL_API settings for its version, and the certificate path must exist *inside* the pod. Some etcd images ship `etcdctl`, others may require a separately installed etcd client. Run a `member list` against an appropriate endpoint to verify actual voter membership; success from just one local endpoint is not proof of full HA.

Etcd backup guidance: https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/

**Never** remove members, rewrite `/var/lib/etcd`, run `kubeadm reset` or perform a restore as an unreviewed first step. Use documented snapshot/restore procedures in an approved change window.
