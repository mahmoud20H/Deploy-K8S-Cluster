# API server unreachable through VIP

Diagnose **each layer**, from the requester to the API servers:

```bash
# Admin host
nc -zvw3 192.168.1.100 7443
# Uses current kubeconfig; returns API readiness or a meaningful error.
kubectl --request-timeout=5s get --raw=/readyz

# VIP owner control-plane host
ip -br addr
sudo ss -lntp | grep ':7443'
sudo systemctl status haproxy keepalived --no-pager
sudo journalctl -u haproxy -n 50 --no-pager

# Check an individual API-server backend from a control plane
nc -zvw3 192.168.1.10 6443
```

1. **VIP not assigned:** debug Keepalived, health script, VRRP and physical network ARP behavior.
2. **VIP assigned, 7443 closed:** HAProxy service/config/firewall.
3. **7443 open but backend down:** kube-apiserver/kubelet/static pods, etcd, TCP 6443 reachability.
4. **TLS certificate error:** wrong VIP SAN, wrong CA or bad kubeconfig endpoint. Never bypass TLS verification for routine administration.
5. **API accepts connections but is unready:** check `/readyz`, etcd quorum, logs and network; LB TCP health can be a false positive.

When testing with `curl -k` to locate a TLS problem, treat results only as diagnostics; use properly trusted certificates for normal client requests.
