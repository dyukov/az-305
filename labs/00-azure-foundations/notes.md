# Notes

## Concepts

### Tenant

My explanation: A container of all Users, Roles (locks and something else - yet unclear concepts)

Example: Contoso Ltd. tenant. Users go like: john_doe@contoso.onmicrosoft.com

### Management Group

My explanation: A group of resource group. Joined for easier simultaneous management. Is OPTIONAL

Example: North Europe, All Development Teams, Factory A and Factory B, etc.

### Resource group

My explanation: Billing item

Example: development, production, or sales and procurement teams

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

My explanation:
Example:

### Availability zones

My explanation:
Example:

### Paired region

My explanation:
Example:

## Observations

- What I did: Logged in to Portal.
- What happened: Found I am an Owner of "Subscription 1"
- Why I think it happened: Probably becausee I am the owner of a Tenant, and there should be at least one `Subscription` for billing purposes, so it is created by default. And I am asigned `Owner` role.

## AWS comparisons

- Azure concept: `Tenant`
- Closest AWS concept: `Organization
- Important differences:

- Azure concept: `Management Group`
- Closest AWS concept:
- Important differences:

- Azure concept: `Subscription`
- Closest AWS concept:
- Important differences:

- Azure concept: `Resource group`
- Closest AWS concept:
- Important differences:

- Azure concept: `Resource`
- Closest AWS concept:
- Important differences:

- Azure concept: `Role`
- Closest AWS concept:
- Important differences:

## Open questions

- Are Users always a Human? (probably not, but then those are called differently maybe? something like AI Agents should exist?)
- Can one person have 2 accounts within a Tenant? For what purpose? (most likely yes. e.g. testing different roles)
- Custom Roles? (prolly possible)
- What roles exist - Owner, Contributor, Reader - only those? (probably custom ones exist)
- What difference between the roles? (probably rights to affect the entity they have a `role assignment` to)
- Can Roles be assigned regarding to Tenant? (probably not)
- Can "Subscription 1" be deleted if I create anothr `Subscription`? (prolly yes)
- Can `User` not be a member of any `Subscription` but still have role assigned on e.g. `Resource` level (prolly yes, prolly `Resources` are the source of The Billing)
- How are rights managed relative to `Tenant`? Something like Admin should exist (prolly Admin must exist, else who would add new `Users`
- `Alerts` are just signal. They will not stop any infrastructure.

## Takeaways

- `User` is a _member_ of `Tenant`
- `Role` is _assigned to_ `User` relative to some item `Management Group`, `Subscription`, `Resource Group`, `Resource`
- `Alert` "actual" = money spent, "forecasted" predicted for the month.
- `Alerts` are also **slow!**
- An **expensive VM** could go past $14 **before** the first email, so **cleaning up is your real protection**.

### FOR THE EXAM

- budgets only send alerts, don't stop resources.
- To act on an alert automatically, you connect the budget to an action group, which can trigger something like an Automation runbook that shuts down VMs.

### Answers

| Question              | Answered by                                                                                  |
| --------------------- | -------------------------------------------------------------------------------------------- |
| Who are you?          | Tenant (Entra ID)                                                                            |
| What may you do here? | Role assignment (Azure RBAC) on a management group, subscription, resource group or resource |

| You said                                   | What Azure does                                                                                                                                                                         | 💀  | 💀  |
| ------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --- | --- |
| At least one management group should exist | Yes. Each tenant has one root management group, and its ID is the tenant ID. That's why both start with 7403.                                                                           | ✅  |     |
| At least one subscription should exist     | No. A tenant can have zero subscriptions, for example a company that only uses Microsoft 365.                                                                                           | ❌  |     |
| Reader can be revoked lower down           | No, and this is a `common exam trap`. Roles add up, so you can't remove an inherited role at a lower level. You remove it where it was assigned, or assign it lower in the first place. | ❌  | 💀  |
