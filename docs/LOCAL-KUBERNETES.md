# Free local Kubernetes (no AWS)

## On your own machine (real Kubernetes)
Prereqs: Docker, [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation), kubectl.

```bash
bash scripts/deploy-local-kind.sh
# in another terminal:
curl localhost:8080/ ; curl localhost:8080/health
curl localhost:8080/ready ; curl localhost:8080/metrics
kubectl -n production get pods -w        # kill a pod, watch it restart:
kubectl -n production delete pod -l app=platform --field-selector=status.phase=Running | head -1
kind delete cluster --name platform-local   # teardown, $0
```

The script builds the image, loads it into kind (no registry push),
applies namespace/configmap/deployment(2 replicas)/service, waits for
rollout, and port-forwards. It deliberately skips `k8s/ingress.yaml`
(AWS ALB annotations) and `k8s/hpa.yaml` (needs metrics-server).

## What was verified Dec 28, 2026 (honest limits)
- GitHub Actions CI green: runs #19 and #20 (after the Dec 28 CI fix).
- Unit tests 4/4; `k8s/*.yaml` + `argocd/application.yaml` parse as YAML
  (Deployment/Service/Namespace/ConfigMap/HPA/Ingress/Application).
- A 2-replica local process drill (same app, ports 18081/18082, health/
  ready/metrics + kill-and-restart one replica) — see
  `docs/evidence/local-drill-2026-12-28.txt`.
- **Not verified in the build VM:** an actual Kubernetes cluster. The VM
  has no Docker/kubectl and its cgroup v2 hierarchy exposes no cpu/memory
  controllers (`/sys/fs/cgroup/cgroup.controllers` is empty), so k3s
  v1.31.4 fails with `failed to find cpu cgroup (v2)` and rootless k3s
  fails on `net.ipv4.ip_forward`. That is a VM limit, not an app/manifest
  failure — but do not claim "deployed to Kubernetes" until the kind
  script above is run on a normal machine and pods are seen Running.
- **Not deployed to AWS/EKS.** No cloud resources, no charges.
