# Terraform address refactor lab

A local Terraform practice exercise with a fictional three-service registry.
The same three services arrive in a new order. The module uses numerical
`count` addresses, so the new order makes Terraform plan to replace all
three objects even though no service has changed.

**Goal:** Move the existing objects to name-keyed addresses. Prove Terraform
can process the reordered list with zero creates, updates, or destroys and
that each service retains its original ID.

## Start here

Open [RUNBOOK.md](RUNBOOK.md) and work through it in order from a fresh clone.
Use Terraform 1.4 or newer in the 1.x series. No account, credential, external
provider, container, or cloud resource is needed. `terraform_data` only
stores synthetic objects in the clone's local state. It creates no service.

- `main.tf`: passes names into the local registry module.
- `modules/registry/main.tf`: the starting count-based implementation.
- `registry.auto.tfvars`: the original order used to seed local state.
- `fixtures/reordered.tfvars`: exactly the same names in a different order.

Do not use this lab against a real Terraform workspace. Do not apply the
unsafe rehearsal plan or commit state, saved plans, or evidence files.

MIT. See [LICENSE](LICENSE).
