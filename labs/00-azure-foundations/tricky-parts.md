# Tricky parts

## A resource group's region is not its resources' region

**Looks like:** everything in a group lives in the group's region.

**Actually:** The group's region only decides where its metadata is stored. Resources may be in any region, as exercise 4 shows.

**Exam signal:** "the resource group is in West Europe. Where is the virtual machine?" The question does not tell you yet.

## Tags are not inherited

**Looks like:** tagging a resource group tags what is inside.

**Actually:** Resources do not take tags from their group. Azure Policy can copy them.

**Exam signal:** "cost report by department" plus "tags on the resource group" needs a policy.

## A budget does not stop spending

**Looks like:** reaching the budget turns resources off.

**Actually:** It sends an alert. Stopping something needs an action group that starts automation you wrote.

**Exam signal:** "must be notified" is a budget. "Must be shut down" is a budget plus automation.

## A paired region is not automatic protection

**Looks like:** North Europe is paired with West Europe, so the application fails over.

**Actually:** Pairing [adds no failover by itself](https://learn.microsoft.com/en-us/azure/reliability/regions-paired). A few services such as geo-redundant storage use the pair, and you design the rest. Newer regions often have no pair at all.

**Exam signal:** an answer that relies on "the paired region" without a replication service is wrong.

## A subscription belongs to one tenant, a tenant can have many subscriptions

**Looks like:** two companies can share a subscription by connecting both tenants.

**Actually:** A subscription trusts exactly one tenant. Outsiders are invited as guests. Moving a subscription to another tenant [permanently deletes its role assignments](https://learn.microsoft.com/azure/role-based-access-control/troubleshooting).

**Exam signal:** "after the acquisition, the subscription is moved to the parent company's tenant".
