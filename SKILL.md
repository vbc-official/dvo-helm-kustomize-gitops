---
name: dvo-helm-kustomize-gitops
description: >-
  Use when: Teams apply ad-hoc kubectl changes in production, causing configuration drift and non-reproducible cluster states. Structures declarative GitOps delivery pipelines using Helm charts, Kustomize overlays, and ArgoCD/Flux sync policies with drift detection and safe promotion. Produces: Clean Helm/Kustomize base and per-environment overlay structure. | Kích hoạt khi cần: Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD - Tổ chức pipeline phân phối GitOps khai báo bằng Helm chart, Kustomize overlay và chính sách đồng bộ ArgoCD/Flux có phát hiện sai lệch và nâng cấp an toàn..
---

# GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD (Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Cloud, DevOps & Platform | **Repository:** `vbc-official/dvo-helm-kustomize-gitops`
> **VI Summary:** Tổ chức pipeline phân phối GitOps khai báo bằng Helm chart, Kustomize overlay và chính sách đồng bộ ArgoCD/Flux có phát hiện sai lệch và nâng cấp an toàn.

## 1. When to Use / Khi nào kích hoạt
- Teams apply ad-hoc kubectl changes in production, causing configuration drift and non-reproducible cluster states.
- Managing multi-environment deployments (dev, staging, prod) with duplicated YAML manifests.
- Setting up automated progressive sync, pruning, and rollback via ArgoCD or Flux.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Git is the single source of truth; cluster state is continuously reconciled by an in-cluster controller.
- Separate application source repositories from environment configuration repositories to avoid CI loops and isolate blast radius.
- Use Helm for packaging reusable templates and Kustomize overlays (or Helm values files) for clean environment-specific overrides.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Environment Matrix** | Target clusters and namespaces (dev, staging, prod) and promotion order. |
| **Chart or Manifest Source** | Upstream Helm chart version/repo or internal Kustomize base structure. |
| **Sync & Pruning Policy** | Automated vs manual sync for prod, selfHeal, prune, and sync-wave ordering. |
| **Secret Strategy** | External Secrets Operator, Sealed Secrets, or SOPS/age integration. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Structure Base and Environment Overlays
  - Organize base manifests or umbrella Helm chart with strict values.schema.json validation.
  - Create per-environment overlays or values-<env>.yaml files containing only environment deltas.

### Step 2: Define GitOps Application and ApplicationSet Manifests
  - Author ArgoCD Application or ApplicationSet specs pointing to pinned Git revisions/tags or SemVer constraints.
  - Configure syncOptions such as CreateNamespace=true, ServerSideApply=true, and PrunePropagationPolicy=foreground.

### Step 3: Implement Sync Waves and PreSync Hooks
  - Annotate CRDs, namespaces, and database migration Jobs with argocd.argoproj.io/sync-wave to enforce ordering.
  - Configure hook-delete-policy (e.g., BeforeHookCreation) for idempotent migration jobs.

### Step 4: Protect Production with Promotion Gates
  - Require PR reviews and CI manifest rendering checks (helm template / kustomize build) before merging to main/prod branches.
  - Use automated sync with selfHeal in dev/staging, and controlled or PR-gated promotion for production.

### Step 5: Test Rendering, Diffing, and Rollback
  - Run helm lint, kustomize build, and argocd app diff in CI to preview exact cluster changes.
  - Verify Git revert cleanly rolls back the cluster state without manual kubectl intervention.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Pin Helm chart versions to exact SemVer (never 'latest') and pin container images by immutable tag + digest.
- Never store plaintext secrets in Git; reference ExternalSecret or SealedSecret CRDs.
- Keep sync-wave ordering explicit: -1 (Namespaces/CRDs) -> 0 (Configs/DBs) -> 1 (Migrations) -> 2 (Workloads).

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Enabling auto-prune on shared namespaces without scoping, risking accidental deletion of cluster-wide resources.
- [!] Using floating image tags like :main or :latest, which breaks GitOps drift detection and rollback.
- [!] Mixing Helm hooks and ArgoCD sync waves inconsistently, causing jobs to hang or re-run unexpectedly.

### Verification Checklist
- [ ] Clean Helm/Kustomize base and per-environment overlay structure
- [ ] ArgoCD Application/ApplicationSet manifests with explicit sync policies
- [ ] CI validation workflow running helm template / kustomize build and schema checks
- [ ] Documented promotion and Git-revert rollback procedure
