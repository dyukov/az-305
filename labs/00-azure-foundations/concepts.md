# Concepts

## The hierarchy

```mermaid
flowchart TD
  T["Tenant<br/>your organization in Entra ID: who exists"]
  T --> MG["Management group<br/>optional: rules for many subscriptions"]
  MG --> S1["Subscription: production<br/>bill, limits"]
  MG --> S2["Subscription: development<br/>bill, limits"]
  S2 --> RG1["Resource group: orders<br/>shared lifecycle"]
  S2 --> RG2["Resource group: network<br/>shared lifecycle"]
  RG1 --> R1["Storage account"]
  RG1 --> R2["Function app"]
  RG2 --> R3["Virtual network"]
```

Permissions and policies set at one level apply to everything below it.

| Level            | Use it to separate                       | Example                               |
| ---------------- | ---------------------------------------- | ------------------------------------- |
| Management group | Rules shared by several subscriptions    | "Only European regions"               |
| Subscription     | Bills, limits, environments              | Production and development            |
| Resource group   | Things deployed and deleted together     | One application                       |

## What happens when you create something

```mermaid
flowchart LR
  P["Portal"] --> ARM
  C["Azure CLI"] --> ARM
  TF["Terraform or Bicep"] --> ARM
  ARM["Azure Resource Manager<br/>checks identity, role, policy, lock"] --> RP["Resource provider<br/>for example Microsoft.Storage"] --> R["Resource"]
```

Every tool goes through the same door. A policy or lock therefore cannot be avoided by switching tools.

## Failure sizes

```mermaid
flowchart LR
  subgraph NE["North Europe"]
    Z1["Zone 1"]
    Z2["Zone 2"]
    Z3["Zone 3"]
  end
  subgraph WE["West Europe, the paired region"]
    Y1["Zone 1"]
    Y2["Zone 2"]
    Y3["Zone 3"]
  end
  NE -. "only what you configure<br/>is copied" .-> WE
```

| What fails           | What protects you                           |
| -------------------- | ------------------------------------------- |
| A disk or a server   | Copies inside one data center               |
| A data center        | Availability zones                          |
| A whole region       | A second region, and a plan to switch to it |

## Coming from AWS

| AWS                 | Azure                   | Important difference                                                           |
| ------------------- | ----------------------- | ------------------------------------------------------------------------------ |
| Organization        | Tenant and management groups | The tenant also holds all users. Every subscription trusts one tenant     |
| Account             | Subscription            | Users live in the tenant, not in the subscription                              |
| No direct equivalent | Resource group         | Mandatory. Deleting it deletes everything inside                               |
| CloudFormation      | ARM templates and Bicep | Bicep has no state file. Azure itself is the state                             |
| AWS Budgets         | Cost Management budget  | Both warn by default and stop nothing on their own                             |
