# iac-pipeline-smoke

End-to-end test of [azure-iac-template](https://github.com/hanqin-lyu/azure-iac-template): bootstrap, PR checks, approved apply, a blocked privileged role assignment, and destroy. Creates only a user-assigned managed identity and a Reader role assignment (no cost).

| # | Test | Expected |
|---|---|---|
| 1 | PR adding `main.tf` | fmt/validate, Checkov, gitleaks, plan all green; plan in job summary |
| 2 | Merge, approve `production-demo` | identity and Reader assignment appear in `rg-iac-smoke-aue` |
| 3 | PR changing the role to `Owner`, merge, approve | apply fails with an authorization error from the RBAC condition |
| 4 | Docs-only PR | heavy steps skipped, "Terraform Plan Preview" still green |
| 5 | Run workflow, mode `destroy`, approve | resource group empty; state blob kept |

Results (11 Dec 2026):
1. Pass: 4 checks and plan green on PR #1 (2 to add).
2. Pass: approved apply created the identity and the Reader assignment.
3. Pass: Owner assignment rejected, "AuthorizationFailed ... ABAC condition that is not fulfilled". Side effect: the Reader assignment was destroyed before the failed create.
