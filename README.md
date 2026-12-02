# Multi-Region EKS Platform with Keyless CI/CD & Tested Failover

Active-passive multi-region Kubernetes API platform across **`us-east-1` (Primary)** and **`us-east-2` (Secondary)** with automated Route 53 DNS failover, DynamoDB Global Tables active-active replication, and keyless GitHub Actions OIDC pipelines.

## Problem Statement

A single-region API—even when deployed Multi-AZ—shares regional control planes, networking, and database dependencies. This platform eliminates single-region downtime by running identical EKS clusters in two AWS regions backed by a globally replicated database and deep dependency health checks.

---

## Architecture

```mermaid
flowchart TD
    Client["Client / API Consumer"] --> R53["Amazon Route 53<br/>(api.vivek.click)<br/>Active-Passive Failover (TTL 30s)"]

    R53 -- "Primary (Healthy)" --> ALB1["ALB (us-east-1)"]
    R53 -. "Secondary (Failover)" .-> ALB2["ALB (us-east-2)"]

    subgraph Region1["us-east-1 (Primary VPC 10.10.0.0/16)"]
        ALB1 -->|"target-type: ip"| EKS1["EKS 1.35 Cluster<br/>FastAPI Pods (2 Replicas)<br/>Pod Identity + ALB Controller"]
        EKS1 --> ECR1["ECR (us-east-1)"]
    end

    subgraph Region2["us-east-2 (Secondary VPC 10.20.0.0/16)"]
        ALB2 -->|"target-type: ip"| EKS2["EKS 1.35 Cluster<br/>FastAPI Pods (2 Replicas)<br/>Pod Identity + ALB Controller"]
        EKS2 --> ECR2["ECR (us-east-2)"]
    end

    EKS1 <-->|"GetItem / PutItem"| DDB1[("DynamoDB Global Table<br/>us-east-1")]
    EKS2 <-->|"GetItem / PutItem"| DDB2[("DynamoDB Global Table<br/>us-east-2")]
    DDB1 <==>|"Async Replication (~1s)<br/>Last-Writer-Wins"| DDB2
```

### CI/CD Flow (Keyless OIDC)

```mermaid
flowchart LR
    PR["Pull Request"] --> CI["GitHub Actions: CI<br/>pytest + docker build<br/>terraform validate + tflint + checkov"]
    CI -. "OIDC: gh-plan (ReadOnly)" .-> AWS["AWS STS"]

    Merge["Merge to main"] --> Gate["production Environment<br/>(Manual Approval)"]
    Gate --> Deploy["GitHub Actions: Deploy<br/>Build once (SHA tag) -> Push ECR (both regions)<br/>kubectl apply -k (active clusters)"]
    Deploy -. "OIDC: gh-deploy (main only)" .-> AWS
```

---

## Key Engineering Decisions & Trade-offs

- **Shallow (`/healthz`) vs. Deep (`/health`) Health Checks:** ALB target groups hit `/healthz` (`200 OK`) so pods aren't crash-looped during DB blips; Route 53 polls `/health` (2-second fail-fast DynamoDB `get_item`), returning `503` on dependency failure to trigger regional failover.
- **Public Subnets Only (Lab Budget Trade-off):** Skipped NAT Gateways (~$65–$130/mo across two regions) in favor of public subnets with `kubernetes.io/role/elb = 1`. In production, worker nodes would run in private subnets behind NAT Gateways or VPC Endpoints.
- **Kustomize Over Helm for App Manifests:** Shared `deploy/k8s/base/` with thin regional overlays (`us-east-1`, `us-east-2`) applied natively via `kubectl apply -k`.
- **Two-Layer Terraform Split + Native S3 Locking:** `bootstrap/` (S3 state + OIDC) and `persistent/` (ECR, DynamoDB Global Table, Route 53 zone) remain intact while `clusters/` and `dns/` spin up/down cleanly with `use_lockfile = true`.
- **DynamoDB Global Tables:** On-Demand (`PAY_PER_REQUEST`) with DynamoDB Streams; concurrent cross-region writes resolve via **last-writer-wins**.

---

## Measured Failover Results

| Scenario | Trigger | Measured RTO / Failback | Notes |
| :--- | :--- | :--- | :--- |
| **Drill A: App Outage** | `kubectl --context primary scale deploy/failover-api --replicas=0` | **~30–49s RTO** | `02:40:19` (`503` in `us-east-1`) → `02:40:49` (`us-east-2` active) |
| **Automatic Failback** | `kubectl --context primary scale deploy/failover-api --replicas=2` | **~60–90s** | Route 53 health check recovered; traffic returned to `us-east-1` at `02:44:10` |

---

## Repository Structure

```text
├── app/                   # FastAPI app, Dockerfile (linux/amd64, non-root), pytest suite
├── bootstrap/             # S3 state bucket (native lockfile) + GitHub OIDC roles
├── persistent/            # Dual-region ECR, DynamoDB Global Table, Route 53 zone, Pod Identity role
├── modules/region-cluster/# Reusable VPC + EKS 1.35 + ALB Controller IAM + Pod Identity module
├── clusters/              # Multi-region EKS instantiation (us-east-1 & us-east-2)
├── dns/                   # Route 53 /health checks & PRIMARY/SECONDARY failover records
├── deploy/k8s/            # Kustomize base + regional overlays
├── scripts/               # apply-dns.sh, failover-drill.sh, teardown.sh
└── .github/workflows/     # ci.yml (PR checks) & deploy.yml (OIDC multi-region deploy)
```

---

## Quick Start & Safe Teardown

```bash
# 1. Bootstrap & persistent layer (run once)
terraform -chdir=bootstrap init && terraform -chdir=bootstrap apply
terraform -chdir=persistent init -backend-config="bucket=<STATE_BUCKET>" && terraform -chdir=persistent apply

# 2. Provision EKS clusters (~15 min)
terraform -chdir=clusters init -backend-config="bucket=<STATE_BUCKET>" && terraform -chdir=clusters apply

# 3. Configure DNS failover & run live drill
./scripts/apply-dns.sh
./scripts/failover-drill.sh

# 4. Safe teardown (deletes K8s Ingress/ALBs before VPC destroy)
./scripts/teardown.sh
```

*(Note: In a team setup, `terraform apply` would also run through an approval-gated pipeline rather than locally.)*

---

## Verification & Evidence

All screenshots, AWS console captures, CI/CD runs, and live failover drill logs are documented here:
**[Build & Verification Evidence](docs/evidence.md)** | **[Drill Log](docs/drill.log)**
