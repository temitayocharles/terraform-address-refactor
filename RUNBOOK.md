# Runbook: Refactor a Terraform registry without replacing its objects

## 1. Open a fresh lab copy

Open the repository folder in your editor and a terminal. From the folder
containing this file, run `terraform version` and check that Terraform 1.4+
within the 1.x series is installed. Work only in this local copy. If
`terraform.tfstate` already exists, use a fresh clone rather than deleting a
state file you have not identified.

Run:

```sh
mkdir -p evidence
terraform init -input=false
terraform validate
```

Initialization should name the built-in Terraform provider. It does not
download an external provider. Validation should say the configuration is valid.

## 2. Seed the three synthetic objects

Run only with the original ordering in `registry.auto.tfvars`:

```sh
terraform apply
```

Review the plan. In a fresh copy it should show **3 to add, 0 to change, 0 to
destroy**. Type `yes` only for this expected local initialization. Save
the IDs and original addresses:

```sh
terraform output -json service_ids > evidence/ids-before.json
terraform state list
cat evidence/ids-before.json
```

**Record:** Original addresses and their service names: TODO.

## 3. Reproduce the unwanted replacements

```sh
terraform plan -input=false -var-file=fixtures/reordered.tfvars -out=evidence/before.tfplan
terraform show -no-color evidence/before.tfplan
```

Expect **3 to add, 0 to change, 3 to destroy**. Look for `must be replaced`.
The reordered file changed positions, not the members. The plan sees a
different name at each positional address. Do not apply this plan.

**Record:** Replacement summary and one old-to-new name shown in the plan: TODO.

## 4. Refactor the local module

Open `modules/registry/main.tf` in your editor. Derive named instances from
the service names rather than from the list position. Declare the old-to-new
address mappings **inside that module** using the original order from step 2,
not the reordered fixture. Preserve the `service_ids` output keyed by name.

Run `terraform fmt -recursive` and `terraform validate`.

**Record:** Why each move belongs to its original object, and the mapping
you wrote: TODO.

## 5. Verify and apply only the address moves

```sh
terraform plan -input=false -var-file=fixtures/reordered.tfvars -out=evidence/after.tfplan
terraform show -no-color evidence/after.tfplan
```

Verify three address moves and **0 to add, 0 to change, 0 to destroy**. If any
create, update, or destroy remains, stop and fix the mapping. When the saved
plan shows exactly those moves and zero resource changes, run:

```sh
terraform apply -input=false evidence/after.tfplan
terraform output -json service_ids > evidence/ids-after.json
diff -u evidence/ids-before.json evidence/ids-after.json
terraform state list
terraform plan -input=false -detailed-exitcode -var-file=fixtures/reordered.tfvars
```

An empty diff means the same IDs remain. The state addresses should now use
quoted names. The last plan should report no changes and exit 0.

**Record:** Three move lines, zero-change summary, ID comparison and final
plan outcome: TODO.

## 6. Handle a mismatch

- **The unsafe plan says 3 to add and 0 to destroy:** confirm the initial
  apply succeeded in this exact clone. A clean state cannot reproduce a
  replacement of an existing object.
- **The refactor still proposes replacements:** compare the `moved` blocks
  with the original state and check that the name values stayed unchanged.
  A move addresses the same object, not an arbitrary object at that index.
- **A service was removed:** that is a different change. This exercise only
  reorders the same three members.

No live rollback is needed for this exercise. Do not edit the state file
by hand. If you lose track of the starting state, retry in a new disposable
clone. Keep all lab state and plan artifacts out of Git.

[HashiCorp documentation on moved blocks](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)
