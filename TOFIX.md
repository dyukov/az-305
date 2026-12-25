# TOFIX

Documentation review of the whole repo, 2026-12-06. Paths in the "Location" columns are relative to `labs/01-storage-lifecycle/` unless they start from the repo root.

Local Terraform state tracks zero resources, which matches the notes saying the lab was destroyed.

## 1. Blocker: `infra/main.tf` no longer validates

| Location             | Problem                                                                                                                                                                                                                                                          |
| :------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `infra/main.tf:60-79` | The pasted `Contributor { "actions": ... }` JSON isn't HCL, so `terraform validate` will fail. That breaks the "each lab independently deployable" rule. Move it into a `.md` file.                                                                               |
| `infra/main.tf:39-57` | `azurerm_role_definition.custom_vm_operator` uses the all-zero subscription ID. Apply would fail, and it has nothing to do with the storage lab. It's an RBAC exercise, so it belongs in a lab 02 Terraform root. Both of these are uncommitted changes. |

## 2. Factual mistakes

| Location                 | What's wrong                                                                                                  | Correction / hint                                                                                                                                                                                                                                                    |
| :----------------------- | :------------------------------------------------------------------------------------------------------------ | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `planes.md:17`           | "RBAC role was not explicitly added **in Entra ID**"                                                          | This is the most important error. Storage Blob Data roles are **Azure RBAC** assignments on an Azure scope (sub/RG/account/container). **Entra ID roles** (Global Admin, User Admin…) are a separate system that's scoped to the tenant. This is an exam favourite.  |
| `troubleshooting.md:118` | "Entra ID **authentication** failed"                                                                          | Authentication succeeded. **Authorization** failed. This was already flagged in review2.md and is still unfixed.                                                                                                                                                     |
| `notes.md:23`            | Lifecycle "can't verify in an hour because it's set in days, minimum 1 day"                                   | Both parts are off. Hint: (a) what does the docs page say about how often the policy engine runs, and how long a new or changed policy takes to take effect? (b) is `0` a valid days value? Two separate reasons exist: execution timing and blob-age eligibility. |
| `notes.md:17-19`         | Why Shared Key worked                                                                                         | This misses the mechanism. Hint: which **management-plane action** does the CLI call when you omit credentials, and which of your roles includes it?                                                                                                               |
| `hierarchy.md:18`        | Subscription cardinality: "Many per **RG**"                                                                   | It's the other way round: many subscriptions per MG/tenant.                                                                                                                                                                                                          |
| `hierarchy.md:22`        | Delete behaviour: Tenant "Delete everything", MG "Removes container only", Subscription "Must be empty first" | MG: you **can't** delete it while it has child subscriptions or MGs. Tenant: you must remove subscriptions and most objects first. Subscription: cancel → disabled → deleted after a retention period. Check the "Cancel your Azure subscription" docs.              |
| `identity.md:40`         | Region "set in resource definitions **or provider block**"                                                    | The `azurerm` provider has no region setting. Unlike `aws`, location is always set per resource.                                                                                                                                                                     |
| `identity.md:12`         | "Azure checks what that identity is allowed to do. That's where RBAC **and Policy** come in"                  | Policy doesn't evaluate the identity. It evaluates the resource request. `rbac-vs-policy.md:3-5` says so.                                                                                                                                                            |
| `identity.md:9`          | Service principal "created via app registration"                                                              | That's only one route. Managed identities and multi-tenant/gallery apps also create SPs. AZ-305 point: an app registration is the *application object*, and the SP is its per-tenant *instance*.                                                                     |
| `rbac-vs-policy.md:23`   | Contributor = "Everything except assign roles"                                                                | That's too narrow. It also can't manage policy assignments or locks (`Microsoft.Authorization/*/Write`, `*/Delete`), which is exactly what `planes.md` relies on.                                                                                                    |
| `rbac-vs-policy.md:47`   | Modify = "Auto-fix at deploy time"                                                                            | It also fixes existing resources via **remediation tasks**, and it can change only tags and certain properties. The table is missing `Append`, `AuditIfNotExists`, `DenyAction` and `Manual`.                                                                       |
| `hierarchy.md:38`        | Tenant ≈ "AWS Organization (root account)"                                                                    | The AWS term is the *management account*. "Root" means the root user. The mapping is also weak: an Entra tenant is an identity directory, while an AWS Organization groups accounts and billing. The closer identity analogue is the IAM Identity Center identity store. |
| `storage.md:54`          | Account default tier "Hot or Cool (Cold in newer API versions)"                                               | Verify against the current access-tiers doc. Cold is probably now a supported account default, but this is unconfirmed.                                                                                                                                              |
| `notes.md:174-181`       | Lock file example: azurerm `3.85.0`, `~> 3.85`, and `← integrity checksums` inside HCL                        | The real lock file has `4.81.0` / `~> 4.0`. Paste the real header instead.                                                                                                                                                                                           |
| `notes.md:72`            | "Fake" tenantId `72f988bf-…`                                                                                  | That's Microsoft's real corporate tenant ID. It's harmless, but use `00000000-…` for placeholders.                                                                                                                                                                    |

## 3. Docs contradicting the code or the results

| Location                                       | Contradiction                                                                                                                                                                                                                                |
| :--------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `README.md:44` vs `infra/lifecycle.tf:16`      | The README says "do not enable Archive in this lab", but the policy has `tier_to_archive_after_…= 90`. In a disposable lab that rule never fires, so it costs nothing, but document the deviation or drop it.                                |
| `README.md:5`, `:134-145`, `:160-168`          | Status still says "no Azure resources deployed", Results still says "Not tested" and the checklist is unchecked, yet `notes.md:196-207` records real results and cleanup. Move those observations into the Results table.                   |
| Repo root `README.md:28`                       | Lab 01 is still listed as "Planned".                                                                                                                                                                                                         |
| `README.md:57-62`                              | Lists `variables.tf` and `outputs.tf`, but neither exists. The account name and region are hardcoded.                                                                                                                                        |
| `infra/README.md`                              | Still the unfilled template. AGENTS.md requires documenting the auth method, state location, deploy and cleanup there.                                                                                                                       |
| `troubleshooting.md:156`                       | Uses `--auth-mode key` to get a container ID. That conflicts with Exercise 2's "no account keys for routine access" and is also the wrong plane. `az storage container-rm show --query id` is the ARM route.                                 |
| `troubleshooting.md:187-204`                   | `printenv USER_ID` is empty, then `echo $USER_ID` is empty, then "echo USER_ID is filled correctly". It can't be all three. This was flagged in review2.md and is still unfixed. The shell-variable vs exported-variable lesson is still missing too. |

## 4. Corrupted or pasted content

- [ ] **`storage.md:33-43`**: Text was lost in the paste: "Anonymous public read**ount**", "cheapest option, **er.**", "is what" (sentence cut off), "roughly a contain**e** storage account", "copies data**ty** zones", "**asingle**", "works**set**". The `publicAccess` field label should be `allowBlobPublicAccess`.
- [ ] **`planes.md`**: This is a raw chat transcript. Rewrite it as your own notes: the question, your answer, then the correction.
  - It includes UI residue: `✻ Brewed for 8s`, `❯`, `▎`.
  - The `bash`-fenced box-drawing tables break the CLAUDE.md rule that tables use Markdown format.
  - The table at :57-61 is garbled ("sedAuthenticationNotPermitted", "rg-urns keys").
  - The `hcl` block at :74-78 isn't fenced.
  - Question numbering goes 1, 2, 3, 5.
  - Q3 appears twice (:23 and :145).
- [ ] **`review2.md`**: Same chat-paste format, no heading, and its line references are now stale. Most of its items are still open in `troubleshooting.md`, including the CONTAINER_ID root cause, which still isn't written down. Either work through it and delete it, or turn it into a checklist.
- [ ] **`notes.md:189-194`**: An unformatted duplicate of the Lab Results table just below it.

## 5. Nits

- [ ] **Typos:**
  - "Identiuty" (`identity.md:5`)
  - "invalidS" and "result was return" (`troubleshooting.md:48,60`)
  - "seting" (`notes.md:18`)
  - "Easier then" (`notes.md:187`)
  - "To see besser" (`docs/setup.md:54`)
- [ ] **`troubleshooting.md:66`:** "`--resource-group` is not a valid parameter" is too broad. It's not valid on **data-plane** commands only.
- [ ] **Heading and fence formatting:**
  - Stray H1 headings mid-file at `notes.md:94,171`.
  - Trailing colons in headings (`troubleshooting.md:3,106,116…`).
  - Error output sits in `bash` fences; use `text`.
  - `review.md` has no blank lines after its headings.
- [ ] **`docs/b.md:31-34`:** The four inline-code lines render as one paragraph, so use a code block. Also rename the file to `git.md`, retitle the `git amend` heading to `git commit --amend`, and add a warning to force-push only on your own branch.
- [ ] **Empty stub files:** `docs/aws-azure-map.md`, `exam-map.md`, `glossary.md`, `questions.md` and `study-plan.md` are empty (0 bytes).
- [ ] **`.editorconfig` violations:** `infra/main.tf:27-28` have trailing whitespace, and `main.tf`, `providers.tf` and `versions.tf` lack a final newline.
- [ ] **Table alignment:** All tables use `| --- |`. The preference is alignment markers (`:---`), so update `templates/md-table.md` and new tables will follow.

## 6. Places to improve

1. [ ] **Consolidate the AWS comparisons** into the empty `docs/aws-azure-map.md`. They're currently spread across five files and partly duplicated, and one map is easier to revise. Add the analogues that are missing: AWS Config as the analogue for Azure Policy's audit side, and Resource Control Policies alongside SCPs.
2. [ ] **Add a tier facts table to `storage.md`:** minimum retention (Cool 30, Cold 90, Archive 180 days), Archive being offline, rehydration priority and time, and early-deletion billing. Review Q5 asks exactly this.
3. [ ] **Write a "Lesson" for each troubleshooting section.** Section 2's should say that `--auth-mode key` worked only because Owner has `listKeys` and Shared Key is on, which bypasses RBAC. Also note that role assignments can take minutes to propagate.
4. [ ] **Reorder `troubleshooting.md`** so the CONTAINER_SCOPE section comes before the role-assignment section that uses it, and define `$USER_ID` (`az ad signed-in-user show --query id -o tsv`).
5. [ ] **Add error codes to `rbac-vs-policy.md`:** `AuthorizationFailed` for RBAC denials vs `RequestDisallowedByPolicy` for policy denials. On the data plane, it's `AuthorizationPermissionMismatch` vs `KeyBasedAuthenticationNotPermitted`. These are what you'd grep logs for in a real job.
6. [ ] **Add an "Entra roles vs Azure RBAC roles" row** to `hierarchy.md` or `identity.md`, to deal with the `planes.md:17` confusion at its root.
7. [ ] **Lock file note:** Run `terraform providers lock -platform=linux_amd64 -platform=windows_amd64` if Terraform ever runs from both Windows and WSL.
8. [ ] **Fill in `docs/setup.md`** with install commands, tested versions, and `az login --use-device-code` for WSL.
9. [ ] **`review.md` is completely unanswered.** It's the best exam prep in the repo, so answer it before starting lab 02.
