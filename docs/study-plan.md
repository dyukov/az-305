# AZ-104 and AZ-305 study plan

Written for someone who knows cloud concepts from AWS and has almost no Azure experience.

## Estimate

| Part                                      | Hours   |
| ----------------------------------------- | ------- |
| Phase 1: labs 00 to 10, for both exams    | 100     |
| Phase 1: AZ-104 revision                  | 14      |
| Phase 2: labs 11 to 20, for AZ-305        | 55      |
| Phase 2: AZ-305 revision                  | 16      |
| **Total for the Expert certificate**      | **185** |

About 50 of these hours exist only because of AZ-104. The rest is AZ-305 material.

| Study time a week | AZ-104 ready after | AZ-305 ready after |
| ----------------- | ------------------ | ------------------ |
| 20 hours          | 6 weeks            | 10 weeks           |
| **25 hours**      | **5 weeks**        | **8 weeks**        |
| 30 hours          | 4 weeks            | 7 weeks            |

The hours are a planning estimate, not a measurement. After week 1, compare actual hours with the plan and rescale.

## Two exams, one certificate

[Azure Solutions Architect Expert](https://learn.microsoft.com/en-us/credentials/certifications/azure-solutions-architect/) requires the Azure Administrator Associate certification (exam AZ-104) and exam AZ-305.

|                | AZ-104, administrator                    | AZ-305, architect                             |
| -------------- | ---------------------------------------- | --------------------------------------------- |
| Question style | How do you configure this?               | Which service fits these requirements?        |
| Passing score  | 700                                      | 700                                           |
| Time           | [100 minutes](https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/) | [100 minutes, or 120 if it may contain labs](https://learn.microsoft.com/en-us/credentials/support/exam-duration-exam-experience) |
| Official guide | [Skills measured](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104) | [Skills measured](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-305) |
| Practice       | [Practice assessment](https://aka.ms/az104-pa) | [Practice assessment](https://aka.ms/AZ305-PA) |

This plan takes AZ-104 first. You learn how the services behave before you have to choose between them.

You can open Microsoft Learn during both exams, but the clock keeps running. Use it for one or two details, not for every question.
Every objective of both exams is mapped to a lab in [exam-map.md](exam-map.md).

## Route

```mermaid
flowchart TD
  subgraph P1["Phase 1: both exams"]
    direction LR
    L00["00 Foundations"] --> L01["01 Storage"] --> L02["02 Entra ID and RBAC"] --> L03["03 VNet"] --> L04["04 Monitoring"] --> L05["05 Governance"]
    L06["06 VMs and Bicep"] --> L07["07 Containers"] --> L08["08 App Service, Functions"] --> L09["09 Load balancing"] --> L10["10 Backup and DR"]
  end
  P1 --> E1(["Exam AZ-104"])
  E1 --> P2
  subgraph P2["Phase 2: AZ-305"]
    direction LR
    L11["11 Key Vault"] --> L12["12 Azure SQL"] --> L13["13 Cosmos DB"] --> L14["14 Analytics"] --> L15["15 Messaging, APIs"]
    L16["16 Cache, config"] --> L17["17 High availability"] --> L18["18 Hybrid network"] --> L19["19 Migration"] --> L20["20 Capstone"]
  end
  P2 --> E2(["Exam AZ-305"])
```

## Week by week, at about 25 hours

| Week | Lab                             | Hours | What you decide or build                                                          |
| ---- | ------------------------------- | ----- | --------------------------------------------------------------------------------- |
| 1    | 00 Azure foundations            | 4     | Subscription, resource groups, regions and zones, CLI, budget alert               |
| 1    | 01 Storage and lifecycle        | 11    | Redundancy, tiers, lifecycle, protection, SAS, file shares, AzCopy                |
| 1    | 02 Entra ID and RBAC            | 10    | Users, groups, managed identities, role scopes, Conditional Access, PIM           |
| 2    | 03 VNet and private endpoint    | 13    | Subnets, NSGs, peering, routes, Bastion, DNS, private endpoints                   |
| 2    | 04 Monitoring and alerts        | 8     | Log Analytics, KQL, diagnostic settings, alerts, Network Watcher. [Optional: Automation](#lab-04-an-alert-that-shuts-down-a-vm) |
| 3    | 05 Governance                   | 7     | Management groups, Policy, tags, locks, cost control                              |
| 3    | 06 Virtual machines and Bicep   | 14    | Sizes, disks, scale sets, ARM and Bicep, Azure Batch                              |
| 4    | 07 Containers                   | 8     | Container Registry, Container Instances, Container Apps, AKS                      |
| 4    | 08 App Service and serverless   | 9     | Plans, slots, TLS, custom domains, Functions, Logic Apps                          |
| 4    | 09 Load balancing and routing   | 7     | Load Balancer, Application Gateway, Front Door, Traffic Manager                   |
| 5    | 10 Backup and disaster recovery | 9     | RPO and RTO, vaults, backup policies, Site Recovery                               |
| 5    | AZ-104 revision                 | 14    | Timed practice assessments and weak topics. **Then sit AZ-104**                   |
| 6    | 11 Key Vault and secrets        | 4     | Secrets, keys, certificates, access from a managed identity                       |
| 6    | 12 Relational data              | 7     | SQL Database, Managed Instance, SQL on a VM, tiers, scaling                       |
| 6    | 13 Cosmos DB                    | 6     | Partition keys, consistency levels, throughput models                             |
| 6    | 14 Integration and analytics    | 5     | Data Factory, Event Hubs, Stream Analytics, Databricks, Fabric                    |
| 7    | 15 Messaging, events, and APIs  | 6     | Service Bus, Event Grid, Event Hubs, API Management                               |
| 7    | 16 Cache, configuration, deploy | 4     | Managed Redis, App Configuration, pipelines                                       |
| 7    | 17 High availability            | 5     | Zones, paired regions, composite SLA, database failover                           |
| 7    | 18 Hybrid network and security  | 7     | VPN Gateway, ExpressRoute, Virtual WAN, Firewall, hub and spoke                   |
| 8    | 19 Migration                    | 5     | Cloud Adoption Framework, Azure Migrate, database and bulk data moves             |
| 8    | 20 Capstone                     | 6     | Design the whole order platform on Azure and defend it                            |
| 8    | AZ-305 revision                 | 16    | Timed practice assessments and weak topics. **Then sit AZ-305**                   |

## Optional exercises

These are extra. Skip them if a week runs long. Their hours are not in the estimate.

### Lab 04: an alert that shuts down a VM

Status: planned, to be built with lab 04. Allow about 1 hour.

Azure Automation is not a named objective of either exam, but it can appear as an answer option. It runs scripts, called runbooks, on a schedule or when an alert calls them.

**Objective:** see an alert act, not only notify.

```mermaid
flowchart LR
  VM["Test VM"] -- "CPU metric" --> AR["Alert rule"] --> AG["Action group"] --> RB["Automation runbook"]
  RB -- "stops, using a managed identity" --> VM
```

| Step | What you do | What to check |
| :--- | :--- | :--- |
| 1 | Create a small test VM and an Automation account with a system-assigned managed identity | Both are in the lab's own resource group |
| 2 | Start the runbook's stop action before giving the identity a role | It fails on authorization. Having an identity is not the same as having permission |
| 3 | Assign a role that can stop VMs, scoped to the lab's resource group | The same action now works. Start the VM again |
| 4 | Create a CPU alert with a low test threshold and an action group that calls the runbook, with the common alert schema on | The alert fires and a runbook job appears |
| 5 | Read the job output and the VM's power state | The VM is `deallocated`, not only `stopped` |
| 6 | Delete the lab's resource group | No VM, disk, public IP, or Automation account is left |

Keep in mind when building it:

- **Cost:** Automation includes [500 free job minutes a month](https://azure.microsoft.com/en-us/pricing/details/automation/). The VM is the main cost, and its disk is billed even while the VM is deallocated. Delete everything the same day.
- **Trigger:** use a metric alert, not the budget alert. Budgets support action groups [only at subscription and resource group scope](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/tutorial-acm-create-budgets), and they are evaluated every 24 hours, so a budget is too slow for a lab.
- **Region:** check that the chosen region accepts both the VM and the Automation account before writing the steps.
- **AWS analogy:** close to a CloudWatch alarm that starts a Systems Manager Automation runbook. The difference is that the Azure alert rule calls a separate, reusable action group.

Source for the flow and a sample runbook: [Use an alert to trigger an Azure Automation runbook](https://learn.microsoft.com/en-us/azure/automation/automation-create-alert-triggered-runbook).

## Keeping the bill low

- **Destroy each lab the same day.** Every lab ends with a cleanup step and a check that nothing is left.
- Lab 01 is the exception. It waits a day for the lifecycle policy, with only a few tiny files in the account.
- A budget alert only sends a message. It does not stop resources or spending.
- Some resources cost money for every hour they exist, even idle: Azure Firewall, VPN Gateway, Application Gateway, Bastion, AKS nodes, and running virtual machines. Labs that use them say so before you deploy, and offer a paper exercise where a deployment teaches little.

Find anything a lab left behind:

```bash
az group list --tag project=az-305 --query "[].name" -o tsv
```

## How one lab works

| Step | File                    | Share of time | What you do                                             |
| ---- | ----------------------- | ------------- | ------------------------------------------------------- |
| 1    | `concepts.md`           | 25%           | Read the pictures and the comparison tables             |
| 2    | `README.md` and `infra/` | 35%          | Deploy, verify, break, clean up                         |
| 2b   | `admin-tasks.md`        | Extra         | AZ-104 practice by hand, in the labs that cover it     |
| 3    | `tricky-parts.md`       | 10%           | Learn the details that separate two similar answers     |
| 4    | `design-walkthrough.md` | 15%           | Design a part of the order platform, then compare       |
| 5    | `practice-questions.md` | 15%           | Answer first, then open the explanation                 |

## When to book an exam

Work through the labs of the phase first. Then book when both are true:

- You score 80% or more on two separate runs of Microsoft's practice assessment for that exam.
- You can explain why each wrong option is wrong, not only which one is right.

## Practice questions

Questions in this repository are original and written in the style of the exam. They are not copied from the exam:
sharing real exam questions breaks Microsoft's exam agreement and can cost you the certification.
Microsoft's practice assessment is the closest legitimate source, so use it at the end of each phase.

## Names that changed

Older courses and question banks still use the left column.

| Older material says            | Know this instead                                                                                                  |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| Azure Active Directory         | Microsoft Entra ID                                                                                                 |
| Azure AD B2C for a new design  | [Microsoft Entra External ID](https://learn.microsoft.com/en-us/entra/external-id/customers/faq-customers)         |
| Azure Cache for Redis          | [Azure Managed Redis](https://learn.microsoft.com/azure/azure-cache-for-redis/retirement-faq). The old tiers retire in 2027 and 2028 |
| Azure Blueprints               | Deployment stacks and template specs. Blueprints [retires January 31, 2027](https://mc.merill.net/message/AZ564806) |
| VMs reach the internet by default | New virtual networks [default to private subnets](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access). Plan a NAT gateway or another explicit route |

## Free learning paths from Microsoft

- [Architect design prerequisites](https://learn.microsoft.com/en-us/training/paths/microsoft-azure-architect-design-prerequisites)
- [Identity, governance, and monitoring](https://learn.microsoft.com/en-us/training/paths/design-identity-governance-monitor-solutions)
- [Business continuity](https://learn.microsoft.com/en-us/training/paths/design-business-continuity-solutions)
- [Infrastructure](https://learn.microsoft.com/en-us/training/paths/design-infranstructure-solutions)
