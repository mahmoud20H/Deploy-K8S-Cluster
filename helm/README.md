# Helm — install, deploy and verify

Helm manages Kubernetes applications as versioned **charts**. This repository includes a minimal lab chart for a non-privileged nginx web server with two replicas, a ClusterIP service, probes, spread constraints and a PodDisruptionBudget (PDB).

## Install Helm

Follow the current [official Helm install instructions](https://helm.sh/docs/intro/install/). Validate checksum/signature for downloaded binaries where provided. For example, on a workstation with package-manager support, install Helm through your approved package source.

```bash
helm version
helm env
helm lint helm/sample-web
helm template web-demo helm/sample-web --namespace ha-demo
```

## Deploy the demo workload (after Cilium and all workers are Ready)

```bash
kubectl create namespace ha-demo --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install web-demo helm/sample-web --namespace ha-demo --wait --timeout 5m
kubectl -n ha-demo get deployments,pods,services,pdb -o wide
kubectl -n ha-demo rollout status deployment/web-demo-web --timeout=5m
```

For a local test of the ClusterIP service from the admin workstation:

```bash
kubectl -n ha-demo port-forward svc/web-demo-web 8080:8080
# In a second terminal: curl http://localhost:8080/
```

`ClusterIP` is internal-only; this example does **not** publish an Ingress or NodePort.

## Upgrade, rollback and cleanup

```bash
helm -n ha-demo history web-demo
helm -n ha-demo upgrade web-demo helm/sample-web --set replicaCount=3 --wait
helm -n ha-demo rollback web-demo 1 --wait
helm -n ha-demo uninstall web-demo
kubectl delete namespace ha-demo
```

For workloads requiring real HA, test Pod placement, PDB effects, node failure tolerations and stateful storage. A PDB does **not** protect against an abrupt machine power failure.

Production images should be pinned by immutable digest, vulnerability-scanned and mirrored through an approved registry. The sample image tag is intentionally simple for an isolated lab.