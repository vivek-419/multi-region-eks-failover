# Build & Verification Evidence

Visual proof of FinOps guardrails, AWS infrastructure, keyless CI/CD, and live multi-region failover drills.

---

## 1. Account Security & FinOps Guardrails (Phase 0)

- Monthly AWS Budget capped at **$50.00** with alerts at **20% ($10)**, **50% ($25)**, and **80% ($40)**.

![AWS Monthly Budget Configuration](./images/phase0-budget-amount.png)
![AWS Budget Alert Thresholds](./images/phase0-budget-alerts.png)

---

## 2. Persistent Layer, ECR, DynamoDB & IAM (Phase 2)

- Dual-region ECR repos, DynamoDB Global Table (`eks-failover-items`), and OIDC / Pod Identity IAM roles.

![Amazon ECR Private Repository](./images/phase2-ecr-repo.png)
![DynamoDB Global Table](./images/phase2-dynamodb-global-table.jpg)
![DynamoDB Table Details](./images/phase6-dynamodb-details.jpg)
![IAM Roles Overview](./images/phase2-iam-roles.jpg)
![Full IAM Roles & Pod Identity Activity](./images/phase6-iam-roles-full.jpg)

---

## 3. Keyless OIDC CI/CD & ECR Push (Phase 5 & 6)

- PR validation (`pytest`, `docker build`, `terraform validate`, `tflint`, `checkov`) and multi-region deploy (`83055ab`).

![GitHub Actions CI/CD Green Runs](./images/phase5-cicd-green.jpg)
![Multi-Region Deploy Workflow](./images/phase6-deploy-workflow.png)
![ECR Images Pulled](./images/phase6-ecr-images.jpg)

---

## 4. Multi-Region EKS Clusters & Route 53 Failover (Phase 6 & 7)

- 2/2 `failover-api` pods running behind ALBs in `us-east-1` & `us-east-2`, wired to Route 53 `/health` checks.

![Multi-Region Pods and Ingresses](./images/phase6-both-clusters-live.png)
![Route 53 Failover Records](./images/phase7-r53-hosted-zone.jpg)
![Route 53 Health Checks List](./images/phase7-r53-healthchecks-list.jpg)
![Primary Health Check](./images/phase7-r53-hc-primary.jpg)
![Secondary Health Check](./images/phase7-r53-hc-secondary.jpg)

---

## 5. Live Failover & Automatic Failback Drill (Phase 8)

- **Failover RTO:** `02:40:19` (`503` in `us-east-1`) → `02:40:49` (`us-east-2` active) — **~30–49s**.
- **Automatic Failback:** Restored `us-east-1` to `2` replicas → traffic returned to `us-east-1` at `02:44:10`.

![Live Route 53 Failback Drill](./images/phase8-failback-live.jpg)
