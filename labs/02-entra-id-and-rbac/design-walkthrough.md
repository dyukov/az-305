# Design walkthrough

Design who and what may reach the order platform on Azure. Try step 2 on paper first.

## 1. Requirements

The platform exists today on AWS. The people in this exercise are invented.

| Requirement                                                             | What it rules in or out                             |
| ----------------------------------------------------------------------- | --------------------------------------------------- |
| Four workers read their own queue and nothing else                      | One identity each, narrow scopes                    |
| No secrets in code or in GitLab                                         | Managed identities, and federation for the pipeline |
| Three developers manage development and only look at production          | Different roles in different scopes                 |
| Production changes by hand are allowed in an emergency, for two hours, with approval | PIM. A permanent Contributor role is out |
| Customers sign in to the shop with an email address                     | External ID, not accounts in the company tenant     |
| Team leads confirm access every quarter                                 | Access reviews                                      |

## 2. Decisions

| Decision              | Choice                                             | Rejected option and why                                                    |
| --------------------- | -------------------------------------------------- | -------------------------------------------------------------------------- |
| Worker identity       | One system-assigned identity for each worker       | One shared identity gives every worker all four queues                     |
| Worker role           | Service Bus Data Receiver, scoped to one queue or subscription | At namespace scope it would reach every queue                  |
| Pipeline sign-in      | Workload identity federation with GitLab           | A service principal secret must be stored and rotated                      |
| Developers            | A group: Contributor on development, Reader on production | Assignments to single people are forgotten when they change teams  |
| Emergency access      | PIM: eligible Contributor, approval, two hours     | A shared administrator account hides who acted                             |
| Customers             | External ID in an external tenant                  | Guest users in the company tenant mix customers with staff                 |
| Quarterly check       | Access review of the groups, by the team lead      | A calendar reminder removes nobody                                         |

## 3. Architecture

```mermaid
flowchart LR
  Cust["Customer"] --> EXT["External tenant"] --> API["Order API"]
  Dev["Developers group"] -- "Contributor" --> DEV["Subscription: development"]
  Dev -- "Reader" --> PROD["Subscription: production"]
  Dev -. "PIM: Contributor<br/>approval, 2 hours" .-> PROD
  GL["GitLab pipeline"] -- "federated token" --> PROD
  subgraph PROD2["Inside production"]
    W1["Payment worker<br/>own identity"] -- "Data Receiver" --> Q1["Payment queue"]
    W2["Inventory worker<br/>own identity"] -- "Data Receiver" --> Q2["Inventory queue"]
  end
```

## 4. Trade-offs accepted

- PIM and access reviews need paid licenses for the people involved.
- Four identities mean more assignments to manage. Terraform carries that load.
- In an emergency, someone must be awake to approve. Name two approvers.

## 5. Your turn

The four workers are replaced ten times a day by new container instances. Each time, the new worker fails for a few minutes with permission errors. What do you change?

<details>
<summary>Answer</summary>

A system-assigned identity disappears with its resource. Every new instance gets a new identity, which needs a new role assignment, and that can take up to 10 minutes to work.

Use one **user-assigned** identity for each kind of worker. It lives longer than the instances, so its role assignment is already active when a new one starts. Least privilege is kept, because each kind of worker still has its own identity.

</details>
