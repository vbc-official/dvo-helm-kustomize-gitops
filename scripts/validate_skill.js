#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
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
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
