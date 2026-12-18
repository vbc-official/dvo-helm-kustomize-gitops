# GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD (Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD)

> **Category / Danh mục:** Cloud, DevOps & Platform | **Repository:** `vbc-official/dvo-helm-kustomize-gitops` | **License:** MIT

- **EN:** Structures declarative GitOps delivery pipelines using Helm charts, Kustomize overlays, and ArgoCD/Flux sync policies with drift detection and safe promotion.
- **VI:** **Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD** - Tổ chức pipeline phân phối GitOps khai báo bằng Helm chart, Kustomize overlay và chính sách đồng bộ ArgoCD/Flux có phát hiện sai lệch và nâng cấp an toàn.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD** (**Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Teams apply ad-hoc kubectl changes in production, causing configuration drift and non-reproducible cluster states.
- Managing multi-environment deployments (dev, staging, prod) with duplicated YAML manifests.
- Setting up automated progressive sync, pruning, and rollback via ArgoCD or Flux.

**Sample Prompts (EN / VI):**
- *"Use `dvo-helm-kustomize-gitops` to execute GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD for my current project."*
- *"Áp dụng skill `dvo-helm-kustomize-gitops` (Triển khai GitOps liên tục với Helm, Kustomize và ArgoCD) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Git is the single source of truth; cluster state is continuously reconciled by an in-cluster controller.
- Separate application source repositories from environment configuration repositories to avoid CI loops and isolate blast radius.
- Use Helm for packaging reusable templates and Kustomize overlays (or Helm values files) for clean environment-specific overrides.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Environment Matrix** | Target clusters and namespaces (dev, staging, prod) and promotion order. |
| **Chart or Manifest Source** | Upstream Helm chart version/repo or internal Kustomize base structure. |
| **Sync & Pruning Policy** | Automated vs manual sync for prod, selfHeal, prune, and sync-wave ordering. |
| **Secret Strategy** | External Secrets Operator, Sealed Secrets, or SOPS/age integration. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Environment Matrix": "<Target clusters and namespaces (dev, staging, pr>",
  "Chart or Manifest Source": "<Upstream Helm chart version/repo or internal Kus>",
  "Sync & Pruning Policy": "<Automated vs manual sync for prod, selfHeal, pru>",
  "Secret Strategy": "<External Secrets Operator, Sealed Secrets, or SO>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Pin Helm chart versions to exact SemVer (never 'latest') and pin container images by immutable tag + digest.
- Never store plaintext secrets in Git; reference ExternalSecret or SealedSecret CRDs.
- Keep sync-wave ordering explicit: -1 (Namespaces/CRDs) -> 0 (Configs/DBs) -> 1 (Migrations) -> 2 (Workloads).

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Enabling auto-prune on shared namespaces without scoping, risking accidental deletion of cluster-wide resources.
- [!] Using floating image tags like :main or :latest, which breaks GitOps drift detection and rollback.
- [!] Mixing Helm hooks and ArgoCD sync waves inconsistently, causing jobs to hang or re-run unexpectedly.

### Verification Checklist
- [ ] Clean Helm/Kustomize base and per-environment overlay structure
- [ ] ArgoCD Application/ApplicationSet manifests with explicit sync policies
- [ ] CI validation workflow running helm template / kustomize build and schema checks
- [ ] Documented promotion and Git-revert rollback procedure

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dvo-helm-kustomize-gitops.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dvo-helm-kustomize-gitops` (Windows) or `~/.gemini/config/plugins/dvo-helm-kustomize-gitops` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dvo-helm-kustomize-gitops/` into `.agents/skills/dvo-helm-kustomize-gitops` or `.claude/skills/dvo-helm-kustomize-gitops`.

### Repository Layout / Cấu trúc tệp
```text
dvo-helm-kustomize-gitops/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dvo-helm-kustomize-gitops/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
