# Runbook
## App down alert
1. `kubectl get pods -n production` / `docker compose ps`
2. Logs: `kubectl logs deploy/platform -n production`
3. Check /health, readiness probe, recent Argo CD sync / git revert to rollback.
4. Record RCA: timeline, cause, fix, prevention.
## Rollback
GitOps: `git revert <bad-commit>` -> Argo CD syncs. Helm: `helm rollback platform`.
