---
paths:
  - "**/*.tf"
  - "**/*.tfvars"
  - "**/*.tftpl"
  - "**/*.hcl"
---
# Terraform / OpenTofu guidelines

Short form of AWS's guide. When a case isn't covered here (module sources and registries, provider
setup for several accounts, tests, version upgrades), read the full page before deciding:
https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/structure.html
A repo's own `AGENTS.md` wins where it differs (e.g. Terragrunt generating providers and backends).

## State and tfvars

- `*.tfstate*` never goes into git: it holds secrets in plain text. Check with `git check-ignore -v`
  before committing. Never delete a local state file without asking; it may be the only record.
- `*.tfvars` and non-secret config **are committed**, so CI can run the same config. No secrets or
  emails in them: use `TF_VAR_*` (from `~/.zshrc.local`, later CI secrets), a gitignored
  `secrets.auto.tfvars`, or SOPS. Run gitleaks on staged changes before every commit.

## Files

- `main.tf` (resources, module calls), `variables.tf`, `outputs.tf`, `locals.tf`, `versions.tf`.
  Split `main.tf` by purpose (`iam.tf`) only once it's hard to review; not one file per service.
- Data sources sit next to the resource that uses them; `data.tf` only when there are many.
- Only root modules configure providers and backends. Reusable modules declare
  `required_providers` with `>=`; root modules pin with `~>`. Commit `.terraform.lock.hcl` in roots.
- A reusable module gets a `README.md`: what it creates and what it expects from the caller.

## Modules

- One module per capability the architecture talks about (network baseline, archive bucket), not
  per resource type and not one per whole app. Don't wrap a single resource with pass-through vars.
- Keep the tree flat (at most two levels). Wire modules together in the root, don't chain them.
- Every resource a module creates is reachable through an output; build outputs from resource
  attributes (`aws_s3_bucket.this.id`), never echo input variables.

## Variables and naming

- Every variable has a `type` and a `description`. Give a default only when one value fits every
  environment. Expose a variable only when a caller needs to change it; use a local otherwise.
- `snake_case` names, singular, don't repeat the type (`aws_s3_bucket.archive`, not `.archive_bucket`).
  A type's only resource is `this` (or `main`).
- Units in numeric names (`size_gb`, `retention_days`); booleans read positive (`enable_x`).

## Resources

- Use separate attachment resources over inline blocks (`aws_s3_bucket_versioning`,
  `aws_vpc_security_group_ingress_rule`, `aws_iam_role_policy_attachment`); inline and separate
  management of one object fight forever.
- Tag everything taggable; shared tags go in the provider's `default_tags`. The AWS page lists a
  full set (`Name`, `AppId`, `AppRole`, `AppPurpose`, `Environment`, `Project`, `CostCenter`) for
  cost attribution; we defer it until there are enough projects to need it, and tag only for
  tracing back to the code (`managed-by`, `repo`, `unit`).
- AWS provider 6: one provider covers several regions via the resource's `region` argument. Lock
  each provider to its account with `allowed_account_ids`.

## Changes and checks

- Rename, move, adopt or drop with `moved`, `import` and `removed` blocks, not `state` commands, so
  the plan shows it. Confirm the plan says move/import, not destroy + create.
- Before committing: `fmt`, `validate`, `tflint`; a scanner (`trivy config`) where available.
