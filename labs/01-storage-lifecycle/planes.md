# Management Plane (Control Plane) vs. Data Plane

Security recommendation
For production, prefer Entra ID and Managed Identities, disable Shared Key authorization where supported, and issue short-lived user delegation SAS tokens when delegation is necessary.

Relevant Terraform setting:
`shared_access_key_enabled = false`

Azure Storage authentication modes
Azure CLI supports only two values for `--auth-mode`:

- `login` — Microsoft Entra ID authentication.
- `key` — Shared Key authentication.

1. If you run this without `--auth-mode login` and it succeeds, what does that prove about your `data-plane` permissions, and what doesn't it prove?
   `--auth-mode key` is the default setting. My permissions are Owner or Contributor.
   It does not prove that I am really allowed to access the content (Because RBAC role was not explicitly added in Entra ID).
   But it is also possible I do have the "Storage Blob Data Owner" or "Storage Blob Data Contributor"

2. If you uncommented `shared_access_key_enabled = false` and ran terraform apply, what would happen to the `--auth-mode key` commands in your troubleshooting notes?
   Error would be thrown. Not sure which, but something like "access denied"

3. A colleague with Contributor says, "I can't read blobs with `--auth-mode login`, so I can't touch the data." Are they right? What would you change in the lab's `main.tf` to make that statement true?
   Bullshit! He can read the stuff using Storage Account Shared Key! To forbid this I uncomment `shared_access_key_enabled = false`

Correct. The colleague is wrong. Contributor includes listKeys/action, so they can get the account key and read, write or delete any blob without any data role. Disabling Shared Key closes that path.

But it doesn't fully make the statement true

shared_access_key_enabled = false closes the read path. A Contributor still has two other routes to the data:

```bash
┌──────────────────┬─────────────────────────────────────────────────┬────────────────────────────────────────────────────────────────────┐
│  Remaining path  │            Why Contributor can do it            │                             Mitigation                             │
├──────────────────┼─────────────────────────────────────────────────┼────────────────────────────────────────────────────────────────────┤
│ Turn Shared Key  │ It's just                                       │ Azure Policy with a deny effect, using the built-in policy         │
│ back on, then    │ Microsoft.Storage/storageAccounts/write, a      │ "Storage accounts should prevent shared key access". RBAC can't    │
│ call listKeys    │ normal management action                        │ prevent this but Policy can, which ties back to your               │
│                  │                                                 │ rbac-vs-policy.md                                                  │
├──────────────────┼─────────────────────────────────────────────────┼────────────────────────────────────────────────────────────────────┤
│ Delete the       │ Management-plane delete. Destroying the data    │ Resource lock (CanNotDelete). Contributor can't remove locks,      │
│ container or the │ also counts as touching it                      │ because Microsoft.Authorization/*/Delete is in its notActions      │
│  whole account   │                                                 │                                                                    │
└──────────────────┴─────────────────────────────────────────────────┴────────────────────────────────────────────────────────────────────┘
```

What Contributor can't do is give themselves Storage Blob Data Reader: Microsoft.Authorization/\*/Write is also in notActions. So RBAC + Policy + Lock together make the statement true. This is a classic AZ-305 layering question.

If you want to verify it in the lab

You run the commands. Working directory is labs/01-storage-lifecycle/infra. There's no extra cost.

1. Uncomment the line. Also add storage_use_azuread = true to the provider "azurerm" block in providers.tf, so the provider itself doesn't depend on the key.
2. terraform plan. Expected: one in-place update (~) on azurerm_storage_account.lab, not a replace.
3. terraform apply, then test both auth modes:

| Command result                                                                                                             |
| -------------------------------------------------------------------------------------------------------------------------- |
| az storage blob list ... --auth-mode key sedAuthenticationNotPermitted                                                     |
| az storage blob list ... --auth-mode login (you have Storage Blob Data Contributor)                                        |
| az storage account keys list -n staz305la1589sa -g rg-urns keys, because it's an ARM call. The keys just don'twork anymore |

Q2: Mostly correct

You're right that it fails with an "access denied"-style error. The exact result is HTTP 403 with error code KeyBasedAuthenticationNotPermitted. This is what is happening:

- The account still has keys, and az storage account keys list still returns them, because that's an ARM call.
- The blob endpoint refuses any request signed with them.
- Commands that run without --auth-mode fail the same way, because they fall back to the key.
- Account-key SAS tokens stop working too, because they are signed with the key. A user delegation SAS still works, because it's signed with Entra ID credentials.

There's also a Terraform side effect I'd expect but haven't verified here. Some data-plane operations in the azurerm provider use Shared Key by default. With key access disabled, plan or apply can fail with the same 403 unless the provider is told to use Entra ID:

hcl
provider "azurerm" {
features {}
storage_use_azuread = true
}

Your container uses storage_account_id, which azurerm 4.x manages through ARM, so it might not be affected. The safe pattern is to enable storage_use_azuread whenever you turn off shared keys. Check the azurerm storage_use_azuread provider docs before you rely on it.

5. If your company moved this lab subscription to a different Entra tenant, what would happen to your Storage Blob Data Contributor assignment, and why?

Storage Blob Data Contributor assignment would void

Correct on what happens. The assignment would be removed. Microsoft documents that transferring a subscription to another tenant deletes all Azure role assignments, which is stronger than leaving them broken.

The question also asked why, and that's the part the exam checks. One hint:

▎ A role assignment = principal (object ID) + role + scope.
▎ Which of those three belongs to the tenant, and what does the new tenant know about it?

Answer in one or two sentences. Then, as a follow-up: what else in a subscription would break in the same move, for the same reason? Look at the "Consequences" list in my last message.

✻ Brewed for 8s · done 7:49 PM

❯ principal in new tenant will be new, role is probably same guid if it is one of default roles. if it is custom, it does not exist in the new RBAC. scope (subscription) will still have the oldId i think

Good reasoning: three out of three parts are right. One of them needs clarifying.

```bash
┌───────────┬────────────────────────────────────┬────────────────────────────────────────────────────────────────────────────────────────┐
│   Part    │            Your answer             │                                        Verdict                                         │
├───────────┼────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────┤
│           │ Will be different in the new       │ ✅ This is the key reason. The object ID belongs to the old tenant, and the new tenant │
│ Principal │ tenant                             │  has no object with that ID. Even if the same person is invited as a guest, they get a │
│           │                                    │                                     new object ID.                                     │
├───────────┼────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────┤
│           │ Built-in roles keep the same GUID; │ ✅ Correct. Built-in role IDs are the same across all of Azure. Custom roles are tied  │
│ Role      │  custom roles don't exist in the   │    to the old directory and are deleted on transfer, so you have to recreate them.     │
│           │ new tenant                         │                                                                                        │
├───────────┼────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────┤
│           │                                    │  ✅ Correct, and that's why scope isn't the problem: /subscriptions/<same-guid>/...    │
│ Scope     │ Subscription keeps its old ID      │ stays valid. Your wording "still have the oldId" sounded a bit like a fault, but it's  │
│           │                                    │                              the one part that survives.                               │
└───────────┴────────────────────────────────────┴────────────────────────────────────────────────────────────────────────────────────────┘
```

Model answer:

▎ Role assignments point to principals by Entra object ID, and those IDs only exist in the old tenant. The new tenant can't resolve them, so Azure removes the assignments during the transfer. Custom role definitions are removed too. Built-in roles and the subscription scope carry over unchanged.

The follow-up, which you skipped

These break for the same reason, because they reference identities or a tenant ID from the old directory:

- Managed identities, both system-assigned and user-assigned. Their service principals live in the old tenant, so you disable and re-enable them, or recreate them.
- Key Vault: each vault has a tenantId property, and access policies reference old object IDs.
- Anything configured with old object IDs, such as SQL Entra admins, AKS Entra integration and app settings.

The subscription's resources (storage accounts, VMs, data) move unchanged. Only the identity links break.

---

We've now covered:

- control plane vs data plane
- listKeys
- the Shared Key bypass
- Entra ID vs Azure RBAC
- tenant transfer

The last open question connects all of them:

▎ A colleague with Contributor says, "I can't read blobs with --auth-mode login, so I can't touch the data." Are they right? What would you change in infra/main.tf to make that statement true?
