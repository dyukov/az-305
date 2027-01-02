# Notes

## Concepts

### Tenant

My explanation: A container of all Users, Roles (locks and something else - yet unclear concepts)

Example: Contoso Ltd. tenant. Users go like: john_doe@contoso.onmicrosoft.com

### Management Group

My explanation: It groups subscriptions (and other management groups). The root one always exists; adding more is optional.

Example: All development subscriptions

### Subscription

My explanation: A subscription is a billing and access boundary that holds resource groups. It belongs to one tenant, and limits (quotas) apply to it.

Example: separate subscriptions for development, testing and production. Or separate subscriptions per business unit.

### Resource group

My explanation: It holds things that are deployed and deleted together.

Example: order platform: database, app and storage

### Resource

My explanation: The resource itself. Leaf in a graph.

Example: VM, Database, "Claude in Microsoft Foundry (Azure hosted)"

### User

My explanation: A unique `member` of a `Tenant`.

Example: Karl Marx of Contoso Ltd.

### Role

My explanation: `Role` is assigned to a `User` relative to some entity e.g. within `Subscription`, or `Resource Group` or `Resource`

Example: Karl Marx is an `Owner` of "Subscription 1 Resource Group".

### Alerts

My explanation: Email notifications informing about budget limit situation. Set on `Subscription` or `Billing` level. Can be based on `actual` or `forecasted` spendings.
Example: Alerts set 50% forecasted, 70% forecasted, 100% actual.

### Availability zones

My explanation: Data centers (or group of) located in same region. One region can have 0 to N (usually 3) availability zones. Zones are used for **zone-redundant storage (ZRS)**. Locally redundant (LRS) keeps all copies in one data center.
Example: `northeurope` (Ireland) have 3 availability zones. So if Zone redundand replication is enabled data and infrastructure is not lost if one of zones is down.

### Paired region

My explanation: Some but not all regions have a paired regions which will be used by default if **geo-redundand** copying is enabled.
Example: `northeurope` is paired to `westeurope`. (pairing can be checked from CLI)

## Observations

- What I did: Logged in to Portal.
- What happened: Found I am an Owner of "Subscription 1"
- Why I think it happened: Probably becausee I am the owner of a Tenant, and there should be at least one `Subscription` for billing purposes, so it is created by default. And I am asigned `Owner` role.

## Open questions

- Are Users always a Human?
  -- Usually. Apps use **service principals** or **managed identities**. AI agents can have their own identities too, which is the "Agents" item in your Entra screenshot.

- Can one person have 2 accounts within a Tenant? For what purpose?
  -- Yes. A separate admin account is common, for safety.

- Owner, Contributor, Reader - only those? Custom Roles?
  -- There are hundreds of built-in roles, and you can create custom ones.
  -- Reader views. Contributor also changes things. Owner also **gives access to others**

- Can Roles be assigned regarding to Tenant?
  -- **Entra roles**, such as Global Administrator and User Administrator, manage the tenant and its users. They're separate from Azure roles.

- Can "Subscription 1" be deleted if I create anothr `Subscription`?
  -- Yes, by cancelling it

- A role on just one resource?
  -- Users are never members of a subscription. The resource creates the cost, and the subscription collects it.

## Takeaways

- `User` is a _member_ of `Tenant`
- `Role` is _assigned to_ `User` relative to some item `Management Group`, `Subscription`, `Resource Group`, `Resource`
- `Alert` "actual" = money spent, "forecasted" predicted for the month.
- `Alerts` are also **slow!**
- An **expensive VM** could go past $14 **before** the first email, so **cleaning up is your real protection**.

### FOR THE EXAM

- budgets only send alerts, don't stop resources.
- To act on an alert automatically, you connect the budget to an action group, which can trigger something like an Automation runbook that shuts down VMs.
- Exam trap: geo-redundant storage (`GRS`) depends on the region pair, so don't pick it for a region without one.

### Answers

| Question              | Answered by                                                                                  |
| --------------------- | -------------------------------------------------------------------------------------------- |
| Who are you?          | Tenant (Entra ID)                                                                            |
| What may you do here? | Role assignment (Azure RBAC) on a management group, subscription, resource group or resource |

| You said                                     | What Azure does                                                                                                                                                                         | 💀  | 💀  |
| -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --- | --- |
| At least one management group should exist   | Yes. Each tenant has one root management group, and its ID is the tenant ID. That's why both start with 7403.                                                                           | ✅  |     |
| At least one subscription should exist       | No. A tenant can have zero subscriptions, for example a company that only uses Microsoft 365.                                                                                           | ❌  |     |
| Reader can be revoked lower down             | No, and this is a `common exam trap`. Roles add up, so you can't remove an inherited role at a lower level. You remove it where it was assigned, or assign it lower in the first place. | ❌  | 💀  |
| If region has no pair, choose another region | Yes, if you mean adding a second region. You don't have to leave the first one: a missing pair only means Azure hasn't picked a partner for you, so you pick it.                        | ❌  | 💀  |
