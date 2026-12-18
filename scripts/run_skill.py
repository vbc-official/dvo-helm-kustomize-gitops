#!/usr/bin/env python3
"""Python runner and input validator for dvo-helm-kustomize-gitops."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "129",
  "slug": "dvo-helm-kustomize-gitops",
  "title": "GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD",
  "description": "Structures declarative GitOps delivery pipelines using Helm charts, Kustomize overlays, and ArgoCD/Flux sync policies with drift detection and safe promotion.",
  "category": "Cloud, DevOps & Platform",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Environment Matrix",
      "detail": "Target clusters and namespaces (dev, staging, prod) and promotion order."
    },
    {
      "field": "Chart or Manifest Source",
      "detail": "Upstream Helm chart version/repo or internal Kustomize base structure."
    },
    {
      "field": "Sync & Pruning Policy",
      "detail": "Automated vs manual sync for prod, selfHeal, prune, and sync-wave ordering."
    },
    {
      "field": "Secret Strategy",
      "detail": "External Secrets Operator, Sealed Secrets, or SOPS/age integration."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Structure Base and Environment Overlays",
      "actions": [
        "Organize base manifests or umbrella Helm chart with strict values.schema.json validation.",
        "Create per-environment overlays or values-<env>.yaml files containing only environment deltas."
      ]
    },
    {
      "stepTitle": "Define GitOps Application and ApplicationSet Manifests",
      "actions": [
        "Author ArgoCD Application or ApplicationSet specs pointing to pinned Git revisions/tags or SemVer constraints.",
        "Configure syncOptions such as CreateNamespace=true, ServerSideApply=true, and PrunePropagationPolicy=foreground."
      ]
    },
    {
      "stepTitle": "Implement Sync Waves and PreSync Hooks",
      "actions": [
        "Annotate CRDs, namespaces, and database migration Jobs with argocd.argoproj.io/sync-wave to enforce ordering.",
        "Configure hook-delete-policy (e.g., BeforeHookCreation) for idempotent migration jobs."
      ]
    },
    {
      "stepTitle": "Protect Production with Promotion Gates",
      "actions": [
        "Require PR reviews and CI manifest rendering checks (helm template / kustomize build) before merging to main/prod branches.",
        "Use automated sync with selfHeal in dev/staging, and controlled or PR-gated promotion for production."
      ]
    },
    {
      "stepTitle": "Test Rendering, Diffing, and Rollback",
      "actions": [
        "Run helm lint, kustomize build, and argocd app diff in CI to preview exact cluster changes.",
        "Verify Git revert cleanly rolls back the cluster state without manual kubectl intervention."
      ]
    }
  ],
  "rules": [
    "Pin Helm chart versions to exact SemVer (never 'latest') and pin container images by immutable tag + digest.",
    "Never store plaintext secrets in Git; reference ExternalSecret or SealedSecret CRDs.",
    "Keep sync-wave ordering explicit: -1 (Namespaces/CRDs) -> 0 (Configs/DBs) -> 1 (Migrations) -> 2 (Workloads)."
  ],
  "pitfalls": [
    "Enabling auto-prune on shared namespaces without scoping, risking accidental deletion of cluster-wide resources.",
    "Using floating image tags like :main or :latest, which breaks GitOps drift detection and rollback.",
    "Mixing Helm hooks and ArgoCD sync waves inconsistently, causing jobs to hang or re-run unexpectedly."
  ],
  "checklist": [
    "Clean Helm/Kustomize base and per-environment overlay structure",
    "ArgoCD Application/ApplicationSet manifests with explicit sync policies",
    "CI validation workflow running helm template / kustomize build and schema checks",
    "Documented promotion and Git-revert rollback procedure"
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
