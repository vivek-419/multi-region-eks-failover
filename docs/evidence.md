# Build & Verification Evidence

Chronological visual proof of infrastructure provisioning, FinOps guardrails, CI/CD pipelines, and live multi-region failover drills.

---

## Phase 0: Account Security & FinOps Guardrails

- **Account Hardening:** Root user MFA enabled; daily operations isolated to an MFA-protected IAM Admin user (`AdministratorAccess`).
- **Cost Control:** Monthly AWS Budget capped at **$50.00** with actual-cost email alerts configured at **20% ($10)**, **50% ($25)**, and **80% ($40)**.

### AWS Budget Configuration ($50 Monthly Cap)
![AWS Monthly Budget Configuration](./images/phase0-budget-amount.png)

### Progressive Cost Alert Thresholds (20% / 50% / 80%)
![AWS Budget Alert Thresholds](./images/phase0-budget-alerts.png)

---

## Phase 2: Bootstrap & Persistent Infrastructure

- **Remote State & CI/CD Auth (`bootstrap/`):** S3 state bucket (`eks-failover-tfstate-431182550599`) with native S3 lockfile locking, GitHub Actions OIDC provider, and least-privilege `gh-plan` / `gh-deploy` IAM roles.
- **Persistent Multi-Region Layer (`persistent/`):** ECR repositories in `us-east-1` and `us-east-2` (5-image lifecycle policy), DynamoDB Global Table (`eks-failover-items`) with active cross-region replication, Route 53 Hosted Zone, and EKS Pod Identity role (`eks-failover-app-pod-role`).

### Amazon ECR Private Repository (`us-east-1`)
![Amazon ECR Private Repository](./images/phase2-ecr-repo.png)

### DynamoDB Global Table (`eks-failover-items` with Cross-Region Replication)
![DynamoDB Global Table](./images/phase2-dynamodb-global-table.jpg)

### IAM Roles (GitHub OIDC & EKS Pod Identity)
![IAM Roles Overview](./images/phase2-iam-roles.jpg)
