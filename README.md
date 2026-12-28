# Production-Grade Cloud-Native DevSecOps Platform on AWS

> **Honest status (Dec 28, 2026): CI green on GitHub (runs #19, #20); NOT deployed to AWS/EKS.**
> Free local Kubernetes path is ready: `bash scripts/deploy-local-kind.sh`
> (Docker + kind + kubectl on your machine, $0) — see `docs/LOCAL-KUBERNETES.md`.
> In the build VM a real cluster could not run (no Docker/kubectl; cgroup v2
> exposes no cpu/memory controllers, k3s fails `failed to find cpu cgroup (v2)`),
> so a 2-replica process drill was run instead — evidence in
> `docs/evidence/local-drill-2026-12-28.txt`. Do not claim "deployed to
> Kubernetes/AWS" until pods are seen Running via the kind script or on EKS.
> No AWS resources were created and no cloud charges were incurred.

One flagship repo combining the 10-project DevOps roadmap: CI/CD, IaC, GitOps, monitoring, DevSecOps.

## Architecture
```
Developer -> GitHub -> GitHub Actions / Jenkins (test, SonarQube, Trivy, Gitleaks, OWASP)
          -> Docker image -> Amazon ECR (AWS) / local registry
          -> Argo CD (GitOps sync) -> Kubernetes (EKS in AWS, kind/minikube locally)
          -> Flask app (/, /health, /ready, /metrics)
Terraform: VPC, subnets, ALB, EC2 (Jenkins/Ansible target), IAM least-privilege roles
Ansible:   harden/configure EC2 (Docker, users, firewall, node_exporter)
Prometheus + Grafana + Alertmanager: scrape /metrics, dashboards, alerts
```

## What's inside
| Area | Path |
|---|---|
| Flask app (stdlib fallback, zero-dep local run) | `app/` |
| Tests | `tests/` |
| Container | `Dockerfile`, `docker-compose.yml` |
| Jenkins CI/CD | `Jenkinsfile` |
| GitHub Actions CI/CD + security gates | `.github/workflows/ci.yml` |
| Terraform (VPC/EC2/ALB/IAM modules) | `terraform/` |
| Ansible | `ansible/` |
| Kubernetes manifests | `k8s/` |
| Helm chart | `helm/production-devsecops-platform/` |
| Argo CD GitOps | `argocd/application.yaml` |
| Prometheus/Grafana/Alertmanager | `monitoring/` |
| Security config | `sonar-project.properties`, `.gitleaks.toml`, `.trivyignore` |

## Run locally (no AWS, no charges)
```bash
# Option A: zero dependencies (Python 3.10+ stdlib server)
python3 -m app.main            # http://localhost:8080  /health /ready /metrics

# Option B: Flask
pip install -r requirements.txt
flask --app app.main run --port 8080   # or: gunicorn -b 0.0.0.0:8080 app.main:app

# Option C: Docker Compose (app + Prometheus + Grafana)
docker compose up --build
# app http://localhost:8080 | Prometheus http://localhost:9090 | Grafana http://localhost:3000 (admin/admin, local only)

# Tests
python3 -m unittest discover -s tests -v
```

## Deploy to AWS (when you choose — this costs money)
> ⚠️ **Cost warning:** EKS, ALB, EC2, NAT Gateway and ECR incur charges even idle.
> A small EKS + ALB + NAT setup can run tens to hundreds of USD/month. Use `terraform destroy`
> the same day for demos, set an AWS Budget alert first, and prefer local kind/minikube for practice.

1. Prerequisites: AWS account, IAM user/role with admin for setup, AWS CLI, Terraform >=1.5, kubectl, Helm, Docker.
2. Create remote-state bucket + DynamoDB lock table (see commented backend in `terraform/backend.tf`), then uncomment it.
3. `cd terraform && terraform init && terraform plan && terraform apply` (review plan; creates VPC/ALB/EC2/IAM).
4. Build/push image to ECR; update image tag in `helm/.../values.yaml` and `k8s/deployment.yaml`.
5. Point kubectl at EKS (or install kind locally), `helm upgrade --install platform ./helm/production-devsecops-platform`.
6. Install Argo CD, `kubectl apply -f argocd/application.yaml` for GitOps sync/rollback.
7. Configure Jenkins credentials (ECR, SonarQube token, kubeconfig) — never commit secrets.
8. Verify: ALB DNS -> `/health`, Grafana dashboards, Alertmanager test alert. Screenshot/record evidence.
9. Teardown: `helm uninstall`, `terraform destroy`, delete ECR images.

## CI status / Dec 28, 2026 fix
All 18 GitHub Actions runs on Dec 26 failed at **Set up job** before any step ran.
Root cause: the workflow pinned `aquasecurity/trivy-action@0.24.0` (tags <=0.34.2
were poisoned/deleted in the Mar 2026 Trivy supply-chain incident, so that ref no
longer resolves) plus Node 20 actions (`checkout@v4`, `setup-python@v5`,
`gitleaks-action@v2`) after GitHub removed Node 20 from hosted runners (Sep 2026).
Fix in `.github/workflows/ci.yml`: `checkout@v6`, `setup-python@v6`,
`gitleaks-action@v3`, `trivy-action@v0.36.0`, `ignore-unfixed: true` (gate fails on
HIGH/CRITICAL that have fixes), least-privilege `permissions: contents: read`.
Verified locally Dec 28: 4/4 unit tests pass, 16 YAML files parse, Grafana JSON
valid, app serves `/health` and `/metrics`. Docker/Terraform/Helm are not installed
on the build VM, so image build, `terraform validate`, and `helm template` were
**not** run locally — CI is where the image build/scan gets verified.

## CI security gates
Tests -> Gitleaks (secrets) -> SonarQube (quality) -> Trivy (image CVEs, fail HIGH/CRITICAL) ->
OWASP Dependency-Check -> build/push -> deploy. Gates are in Jenkinsfile + GitHub Actions;
Sonar/OWASP stages need their servers/tokens configured to actually run.

## Interview talking points (honest)
- "I built it local-first so I could test everything without cloud cost; AWS path is codified in Terraform/Helm/Argo CD."
- Explain request flow, GitOps reconciliation + rollback (git revert), Terraform modules/state locking, IAM least privilege.
- Explain metrics: request counter/latency histogram exposition at `/metrics`, Prometheus scrape, alert rules.
- Failure drill: kill a pod / break readiness probe, watch Kubernetes restart + Alertmanager fire, document RCA.
- Trade-offs: EKS vs EC2+Compose cost, Jenkins vs GitHub Actions, Helm templating vs raw manifests.

## Roadmap mapping
Week 1 AWS Infra (Terraform/Ansible) · Week 2 CI/CD (Jenkins/Docker/K8s) ·
Week 3 Monitoring+GitOps (Prometheus/Grafana/Argo CD) · Week 4 DevSecOps+docs.
