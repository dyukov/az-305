# Concepts

## Two systems with similar words

```mermaid
flowchart LR
  subgraph E["Microsoft Entra ID: who are you?"]
    U["User"]
    G["Group"]
    MI["Managed identity"]
    ER["Entra roles<br/>manage users, apps, settings"]
  end
  subgraph Z["Azure RBAC: what may you do with resources?"]
    AR["Azure roles<br/>Owner, Contributor, Reader, data roles"]
    RES["Subscriptions and resources"]
  end
  U --> G
  G -- "role assignment" --> AR
  MI -- "role assignment" --> AR
  AR --> RES
```

A Global Administrator controls the left side and has **no** access to the right side by default. An Owner controls the right side and cannot create users.

## A role assignment has three parts

```mermaid
flowchart LR
  W["Who<br/>group: order operators"] --> A(("Role<br/>assignment"))
  R["What<br/>role: Blob Data Reader"] --> A
  S["Where<br/>scope: container orders"] --> A
```

| Scope, from wide to narrow | Reaches                              |
| -------------------------- | ------------------------------------ |
| Management group           | All its subscriptions                |
| Subscription               | All its resource groups              |
| Resource group             | All its resources                    |
| Resource, or a part of it  | One account, or one container        |

Assignments are inherited downward and **add up**. You cannot take away at a lower level what a higher level gives.

## Which built-in role?

| Need                                          | Role                              |
| --------------------------------------------- | --------------------------------- |
| Everything, including giving access to others | Owner                             |
| Manage resources, but not access              | Contributor                       |
| Look at resources                             | Reader                            |
| Manage access, and nothing else               | User Access Administrator, or the narrower Role Based Access Control Administrator |
| Read or change the data inside                | A role with **Data** in its name  |

## Which identity for a program?

```mermaid
flowchart TD
  Q1{"Where does it run?"}
  Q1 -- "In Azure" --> Q2{"Do several resources<br/>need the same access?"}
  Q2 -- No --> SA["System-assigned<br/>managed identity"]
  Q2 -- Yes --> UA["User-assigned<br/>managed identity"]
  Q1 -- "GitHub, GitLab, another cloud" --> WI["Workload identity federation<br/>no stored secret"]
  Q1 -- "Somewhere without federation" --> SP["Service principal<br/>with a certificate"]
```

|                       | System-assigned              | User-assigned                       |
| --------------------- | ---------------------------- | ----------------------------------- |
| Created and deleted   | With its resource            | On its own                          |
| Shared by resources   | No                           | Yes                                 |
| Access ready before deployment | No                  | Yes                                 |

## Which Entra feature?

| Requirement                                            | Feature                       | License            |
| ------------------------------------------------------ | ----------------------------- | ------------------ |
| Ask for a second factor from unknown places or devices | Conditional Access            | P1                 |
| React to a risky sign-in or a leaked password          | Entra ID Protection           | P2                 |
| Administrator rights only when needed, for a few hours | Privileged Identity Management | P2 or Governance  |
| Confirm every quarter who still needs access           | Access reviews                | P2 or Governance   |
| Let people request a package of access with approval   | Entitlement management        | P2 for part, Governance for all |
| Employees of a partner company use your apps           | External ID, business guests  | Has a free allowance |
| Customers sign in to your shop                         | External ID, external tenant  | Has a free allowance |

## Users from an on-premises directory

| Method                      | Where the password is checked       | Choose it when                                     |
| --------------------------- | ----------------------------------- | -------------------------------------------------- |
| Password hash sync          | In Entra ID                         | Default. Works when on-premises is down            |
| Pass-through authentication | On-premises, through an agent       | On-premises rules, such as sign-in hours, must apply at once |
| Federation                  | By your own federation server       | A requirement the other two cannot meet            |

## Coming from AWS

| AWS                       | Azure                        | Important difference                                                      |
| ------------------------- | ---------------------------- | ------------------------------------------------------------------------- |
| IAM role for a Lambda     | Managed identity             | The identity gets role assignments. It does not contain a policy document |
| IAM policy                | Role definition              | It carries no scope of its own. The assignment adds the scope             |
| Explicit `Deny`           | Deny assignment              | You cannot write one freely in RBAC. Azure creates them, for example with deployment stacks |
| IAM Identity Center       | Entra ID                     | There is no separate set of IAM users in each subscription                |
| Cognito                   | External ID, external tenant | Same purpose for the shop's customers                                     |
