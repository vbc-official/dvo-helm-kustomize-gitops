<#
.SYNOPSIS
PowerShell runner for standalone skill repository dvo-helm-kustomize-gitops.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/dvo-helm-kustomize-gitops'
)

$ErrorActionPreference = 'Stop'
$SkillId = '129'
$SkillSlug = 'dvo-helm-kustomize-gitops'
$RepoUrl = 'https://github.com/vbc-official/dvo-helm-kustomize-gitops.git'

$RequiredInputs = @(
    @{ Field = 'Environment Matrix'; Detail = 'Target clusters and namespaces (dev, staging, prod) and promotion order.' },
    @{ Field = 'Chart or Manifest Source'; Detail = 'Upstream Helm chart version/repo or internal Kustomize base structure.' },
    @{ Field = 'Sync & Pruning Policy'; Detail = 'Automated vs manual sync for prod, selfHeal, prune, and sync-wave ordering.' },
    @{ Field = 'Secret Strategy'; Detail = 'External Secrets Operator, Sealed Secrets, or SOPS/age integration.' }
)
$Checklist = @(
    'Clean Helm/Kustomize base and per-environment overlay structure',
    'ArgoCD Application/ApplicationSet manifests with explicit sync policies',
    'CI validation workflow running helm template / kustomize build and schema checks',
    'Documented promotion and Git-revert rollback procedure'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'GitOps Continuous Delivery with Helm, Kustomize, and ArgoCD'
            Category = 'Cloud, DevOps & Platform'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
