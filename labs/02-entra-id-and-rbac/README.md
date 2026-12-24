# 02 — Entra ID and RBAC

## Status

Ready to start

## Learning objectives

By the end of this lab, I can:

- Separate authentication, Entra roles, and Azure roles.
- Give an application access to data without any password.
- Choose the smallest role at the smallest scope, and predict what a person ends up with.
- Write a custom role when no built-in role fits.
- Recommend Conditional Access, PIM, or access reviews from a requirement.

Exam objectives: authentication, identity management, and authorization (AZ-305), and users, groups, and access to resources (AZ-104).

## Scenario

A worker of the order platform must read new orders. It must not see payroll files in the same account, and there must be no secret to leak.
An operations team may correct order files but never delete them.

## Order of work

1. Read [concepts.md](concepts.md).
2. Do the exercises below.
3. Read [tricky-parts.md](tricky-parts.md).
4. Work through [design-walkthrough.md](design-walkthrough.md).
5. Answer [practice-questions.md](practice-questions.md).
6. Do the [administrator tasks](admin-tasks.md) for AZ-104.
7. Fill in [notes.md](notes.md) and [review.md](review.md) in your own words.

Allow 10 hours.

## Prerequisites

- Tools: Azure CLI, Terraform 1.9 or later
- Azure permissions: Owner on the subscription
- Entra permissions: allowed to create users and groups. You have this if you created the tenant yourself. In a company tenant, skip exercise 4 and most administrator tasks
- Previous labs: 00 and 01

## Resources and costs

| Resource                      | Purpose                          | Cost consideration                                        |
| ----------------------------- | -------------------------------- | --------------------------------------------------------- |
| Users, groups, roles, identity | The subject of this lab         | Free                                                      |
| Storage account, LRS          | Data to protect                  | A few tiny files                                          |
| Container instance            | Runs the worker once             | Billed per second while running. It stops by itself after about a minute |

## Exercises

Deploy first with the steps in [infra/README.md](infra/README.md), and stay in `labs/02-entra-id-and-rbac/infra`. Then:

```bash
RG=$(terraform output -raw resource_group_name)
ACCOUNT=$(terraform output -raw storage_account_name)
echo "order-1,29.90" > /tmp/order.csv
for c in orders payroll; do
  az storage blob upload --account-name "$ACCOUNT" --auth-mode login --container-name $c --name first.csv --file /tmp/order.csv
done
```

If the upload is refused, wait. A new role assignment can take up to 10 minutes.

### Exercise 1 — Read who has access

**Task:** List every assignment that reaches the storage account.

```bash
az role assignment list --scope "$(terraform output -raw storage_account_id)" --include-inherited \
  --query "[].{who:principalName, role:roleDefinitionName, scope:scope}" -o table
```

**Expected result:** Your data role on the account, and your Owner role inherited from the subscription.
The worker is missing, because its role is on the container, one level below.

**Verification:** In the portal, open the `orders` container, then **Access control (IAM)**, and find the worker there.

### Exercise 2 — Run a program without a password

**Task:** Start a container as the worker identity. It lists both containers.

```bash
az container create --resource-group "$RG" --name worker --os-type Linux --cpu 1 --memory 1.5 \
  --image mcr.microsoft.com/azure-cli --restart-policy Never \
  --assign-identity "$(terraform output -raw worker_identity_id)" \
  --command-line "/bin/bash -c 'az login --identity --client-id $(terraform output -raw worker_client_id) --allow-no-subscriptions -o none; for c in orders payroll; do echo == \$c; az storage blob list --account-name $ACCOUNT --container-name \$c --auth-mode login --query [].name -o tsv; done'"
az container logs --resource-group "$RG" --name worker
```

If the log is still empty, wait a minute and run the last command again.

**Expected result:** `first.csv` under `orders`, and a permissions error under `payroll`.

**Verification:** Search the command for a password or key. There is none: Azure gives the identity a token at run time.

### Exercise 3 — Inspect a custom role

**Task:** Read the role that Terraform created.

```bash
az role definition list --name "$(terraform output -raw operator_role_name)" --query "[0].permissions"
```

**Expected result:** Two `actions` for looking at the account, and three `dataActions` for the blobs. None of them ends in `delete`.

**Verification:** Say which line would have to change to allow deletion.

### Exercise 4 — Be the operator

**Task:** Create a group and a test user, give the role to the group, and act as that user.

```bash
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
read -rsp "Password for the test user: " PW; echo
USER_ID=$(az ad user create --display-name "Lab Operator" --user-principal-name "lab-operator@$DOMAIN" \
  --password "$PW" --query id -o tsv)
GROUP_ID=$(az ad group create --display-name lab-order-operators --mail-nickname lab-order-operators --query id -o tsv)
az ad group member add --group "$GROUP_ID" --member-id "$USER_ID"
az role assignment create --assignee-object-id "$GROUP_ID" --assignee-principal-type Group \
  --role "$(terraform output -raw operator_role_name)" --scope "$(terraform output -raw orders_container_id)"
```

Sign in as the user in a separate CLI profile, so your own sign-in stays untouched. Use a private browser window. You may be asked to set up multifactor authentication.

```bash
export AZURE_CONFIG_DIR=/tmp/az-operator
az login --use-device-code --tenant "$DOMAIN" --allow-no-subscriptions
az storage blob upload --account-name "$ACCOUNT" --auth-mode login --container-name orders --name fix.csv --file /tmp/order.csv
az storage blob delete --account-name "$ACCOUNT" --auth-mode login --container-name orders --name fix.csv
az storage blob list --account-name "$ACCOUNT" --auth-mode login --container-name payroll
unset AZURE_CONFIG_DIR
```

**Expected result:** The upload works. The deletion and the payroll list are both refused.

**Verification:** Explain which refusal comes from the *role* and which from the *scope*.

### Exercise 5 — Predict before you check

**Task:** The operator group also gets **Storage Blob Data Contributor** on the resource group. Write down whether the user can now delete `fix.csv`, and whether they can read payroll. Then assign it, wait up to 10 minutes, and repeat the commands of exercise 4.

```bash
az role assignment create --assignee-object-id "$GROUP_ID" --assignee-principal-type Group \
  --role "Storage Blob Data Contributor" --scope "$(az group show --name "$RG" --query id -o tsv)"
```

**Expected result:** Both work now. Roles add up, and the higher scope is inherited by both containers.

**Verification:** Write the rule in one sentence in [notes.md](notes.md).

## Results

| Check                                   | Expected result | Actual result |
| --------------------------------------- | --------------- | ------------- |
| Worker reads `orders`                   | Works           | Not tested    |
| Worker reads `payroll`                  | Refused         | Not tested    |
| Operator uploads                        | Works           | Not tested    |
| Operator deletes                        | Refused         | Not tested    |
| Operator deletes after the second role  | Works           | Not tested    |

## Cleanup

Do this the same day. The manual items must go first, because a role in use cannot be deleted, and Terraform refuses to delete a group that holds resources it does not know.

```bash
az container delete --resource-group "$RG" --name worker --yes
az role assignment delete --assignee "$GROUP_ID" --scope "$(terraform output -raw orders_container_id)"
az role assignment delete --assignee "$GROUP_ID" --scope "$(az group show --name "$RG" --query id -o tsv)"
az ad user delete --id "$USER_ID"
az ad group delete --group "$GROUP_ID"
rm -rf /tmp/az-operator
terraform destroy
az group list --tag project=az-305 --query "[].name" -o tsv
```

**Expected result:** The last command shows nothing from this lab.

## Completion checklist

- [ ] Exercises completed
- [ ] Results verified
- [ ] Design walkthrough done before reading the answer
- [ ] Practice questions scored
- [ ] Administrator tasks done
- [ ] Notes written
- [ ] Review questions answered
- [ ] Resources, test user, and group cleaned up
- [ ] Changes committed

## References

- [Azure roles and Entra roles](https://learn.microsoft.com/en-us/azure/role-based-access-control/rbac-and-directory-admin-roles)
- [Troubleshooting Azure RBAC](https://learn.microsoft.com/azure/role-based-access-control/troubleshooting)
- [Managed identity recommendations](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations)
- [Entra licensing](https://learn.microsoft.com/en-us/entra/fundamentals/licensing)
