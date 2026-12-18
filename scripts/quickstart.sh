#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="129"
SKILL_SLUG="dvo-helm-kustomize-gitops"
REPO_URL="https://github.com/vbc-official/dvo-helm-kustomize-gitops.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Environment Matrix" "Target clusters and namespaces (dev, staging, prod) and promotion order."
  printf '  - %s: %s\n' "Chart or Manifest Source" "Upstream Helm chart version/repo or internal Kustomize base structure."
  printf '  - %s: %s\n' "Sync & Pruning Policy" "Automated vs manual sync for prod, selfHeal, prune, and sync-wave ordering."
  printf '  - %s: %s\n' "Secret Strategy" "External Secrets Operator, Sealed Secrets, or SOPS/age integration."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Clean Helm/Kustomize base and per-environment overlay structure"
  printf '%s\n' "2. [ ] ArgoCD Application/ApplicationSet manifests with explicit sync policies"
  printf '%s\n' "3. [ ] CI validation workflow running helm template / kustomize build and schema checks"
  printf '%s\n' "4. [ ] Documented promotion and Git-revert rollback procedure"
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Structure Base and Environment Overlays"
  printf '   - %s\n' "Organize base manifests or umbrella Helm chart with strict values.schema.json validation."
  printf '   - %s\n' "Create per-environment overlays or values-<env>.yaml files containing only environment deltas."
  printf '%s\n' "2. Define GitOps Application and ApplicationSet Manifests"
  printf '   - %s\n' "Author ArgoCD Application or ApplicationSet specs pointing to pinned Git revisions/tags or SemVer constraints."
  printf '   - %s\n' "Configure syncOptions such as CreateNamespace=true, ServerSideApply=true, and PrunePropagationPolicy=foreground."
  printf '%s\n' "3. Implement Sync Waves and PreSync Hooks"
  printf '   - %s\n' "Annotate CRDs, namespaces, and database migration Jobs with argocd.argoproj.io/sync-wave to enforce ordering."
  printf '   - %s\n' "Configure hook-delete-policy (e.g., BeforeHookCreation) for idempotent migration jobs."
  printf '%s\n' "4. Protect Production with Promotion Gates"
  printf '   - %s\n' "Require PR reviews and CI manifest rendering checks (helm template / kustomize build) before merging to main/prod branches."
  printf '   - %s\n' "Use automated sync with selfHeal in dev/staging, and controlled or PR-gated promotion for production."
  printf '%s\n' "5. Test Rendering, Diffing, and Rollback"
  printf '   - %s\n' "Run helm lint, kustomize build, and argocd app diff in CI to preview exact cluster changes."
  printf '   - %s\n' "Verify Git revert cleanly rolls back the cluster state without manual kubectl intervention."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Pin Helm chart versions to exact SemVer (never 'latest') and pin container images by immutable tag + digest."
  printf '  * %s\n' "Never store plaintext secrets in Git; reference ExternalSecret or SealedSecret CRDs."
  printf '  * %s\n' "Keep sync-wave ordering explicit: -1 (Namespaces/CRDs) -> 0 (Configs/DBs) -> 1 (Migrations) -> 2 (Workloads)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
