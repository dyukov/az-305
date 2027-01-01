# 00 — Azure foundations

## Status

Ready to start

## Learning objectives

By the end of this lab, I can:

- Explain tenant, management group, subscription, resource group, and resource.
- Choose a region, and say what zones and paired regions protect against.
- Get a warning before a lab costs real money.
- Create and delete resources with the CLI and Terraform, and find anything left behind.

Exam objectives: managing subscriptions and resource groups, and managing costs with budgets and alerts (AZ-104). It is the vocabulary for everything in AZ-305.

## Scenario

Before the order platform gets its first Azure resource, you make the subscription safe to experiment in.

## Order of work

1. Read [concepts.md](concepts.md).
2. Do the exercises below.
3. Read [tricky-parts.md](tricky-parts.md) and answer [practice-questions.md](practice-questions.md).
4. Fill in [notes.md](notes.md) in your own words.

Allow 4 hours.

## Prerequisites

- Tools: Azure CLI and Terraform, see [setup](../../docs/setup.md)
- Azure permissions: Owner on the subscription

## Resources and costs

| Resource                      | Purpose                     | Cost consideration      |
| ----------------------------- | --------------------------- | ----------------------- |
| Resource groups               | Containers for the exercise | Free                    |
| Virtual network, empty        | First Terraform resource    | No charge while empty   |
| Budget                        | Warns about spending        | Free. Keep it after the lab |

## Exercises

### Exercise 1 — Find out where you are

**Task:** Sign in and identify your tenant and subscription.

```bash
az login
az account show --query "{subscription:name, subscriptionId:id, tenant:tenantId, user:user.name}" -o table
```

**Expected result:** One subscription, inside one tenant, and you as the user.

**Verification:** Find the same subscription in the portal under Subscriptions. Note its offer type, because free and pay-as-you-go subscriptions behave differently when credit runs out.

### Exercise 2 — Set a budget alert

**Task:** In the portal, open **Cost Management**, choose your subscription, then **Budgets**, and add a monthly budget.

- Amount: what you are willing to spend on this course in a month, for example 20.
- Alerts: 50% actual, 90% actual, and 100% **forecasted**.
- Recipient: your own email.

**Expected result:** The budget shows in the list with your three alerts.

**Verification:** Read it back with `az consumption budget list -o table`. The command group is in preview, so trust the portal if they differ.

A budget only warns. It never stops a resource.

### Exercise 3 — Look at regions

**Task:** List the regions with their pair and number of zones.

```bash
az account list-locations \
  --query "[?metadata.regionType=='Physical'].{name:name, pair:metadata.pairedRegion[0].name, zones:length(availabilityZoneMappings || \`[]\`)}" \
  -o table
```

**Expected result:** `northeurope` is paired with `westeurope`. Some regions show no pair, and some show no zones.

**Verification:** Pick one region without a pair and explain how you would still protect data stored there.

### Exercise 4 — Deploy the same thing twice

**Task:** Create a resource group by hand, then a resource group and a network with Terraform.

```bash
az group create --name rg-az305-lab00-cli --location northeurope --tags project=az-305 lab=00-azure-foundations

export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
az provider register --namespace Microsoft.Network --wait
cd labs/00-azure-foundations/infra
terraform init
terraform apply
terraform output vnet_id
```

**Expected result:** Terraform creates 2 resources. The network is in Sweden Central although its group is in North Europe.

If a region answers `RequestDisallowedByAzure`, it is closed to your subscription. Change the network's `location` in `main.tf` and apply again. See [region access policy errors](https://learn.microsoft.com/en-us/azure/azure-resource-manager/troubleshooting/error-region-access-policy).

**Verification:** Read the resource ID from left to right. It is the hierarchy: subscription, resource group, provider, type, name.

### Exercise 5 — Leave nothing behind

**Task:** Find everything this course created, then remove it.

```bash
az group list --tag project=az-305 --query "[].name" -o tsv
terraform destroy
az group delete --name rg-az305-lab00-cli --yes
az group list --tag project=az-305 --query "[].name" -o tsv
```

**Expected result:** The first list shows two groups. The last one is empty.

**Verification:** Do the same check at the end of every lab.

## Results

| Check                         | Expected result           | Actual result |
| ----------------------------- | ------------------------- | ------------- |
| Budget exists                 | Three alerts              | Not tested    |
| Pair of North Europe          | West Europe               | Not tested    |
| Network region                | Sweden Central            | Not tested    |
| Groups left after cleanup     | None                      | Not tested    |

## Cleanup

Exercise 5 is the cleanup. Keep the budget.

## Completion checklist

- [ ] Exercises completed
- [ ] Budget alert active
- [ ] Practice questions scored
- [ ] Notes written
- [ ] Resources cleaned up
- [ ] Changes committed

## References

- [Azure Resource Manager overview](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/overview)
- [Paired and nonpaired regions](https://learn.microsoft.com/en-us/azure/reliability/regions-paired)
