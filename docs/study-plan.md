# AZ-305 study plan

Written for someone who knows cloud concepts from AWS and has almost no Azure experience.

## Estimate

| Part                                  | Hours   |
| ------------------------------------- | ------- |
| Labs 00 to 19                         | 113     |
| Capstone design                       | 6       |
| Revision and practice assessments     | 16      |
| **Total for AZ-305**                  | **135** |

At 9 hours a week this takes **15 weeks**. At 6 hours a week it takes about 23 weeks, and at 14 hours a week about 10.
The hours are a planning estimate, not a measurement. After lab 02, compare actual hours with the plan and rescale.

**AZ-305 alone does not give you the certificate.** Azure Solutions Architect Expert also requires
[Azure Administrator Associate](https://learn.microsoft.com/en-us/credentials/certifications/azure-solutions-architect/), which is exam AZ-104.
The labs cover a good part of AZ-104, so allow roughly 40 to 60 extra hours for it rather than a second full plan.

## The exam

- Skills measured version: April 17, 2026. [Official study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-305).
- Passing score: 700.
- Expert exams usually have 40 to 60 questions and last [100 minutes, or 120 if the exam may contain labs](https://learn.microsoft.com/en-us/credentials/support/exam-duration-exam-experience). Registration shows the exact time.
- You can open Microsoft Learn during the exam, but the clock keeps running. Use it for one or two details, not for every question.
- The verb in almost every objective is "recommend". You are asked which service fits the requirements, rarely how to click it together.

| Domain                                          | Weight  | Labs                    |
| ----------------------------------------------- | ------- | ----------------------- |
| Identity, governance, and monitoring            | 25–30%  | 02, 04, 05, 06          |
| Data storage                                    | 20–25%  | 01, 07, 08, 09          |
| Business continuity                             | 15–20%  | 15, 16                  |
| Infrastructure                                  | 30–35%  | 03, 10–14, 17, 18, 19   |

Every official objective is mapped to a lab in [exam-map.md](exam-map.md).

## Route

```mermaid
flowchart TD
  subgraph F["Foundations"]
    L00["00 Azure foundations"] --> L01["01 Storage"] --> L02["02 Entra ID and RBAC"] --> L03["03 VNet and private endpoint"]
  end
  subgraph G["Operate and govern"]
    L04["04 Monitoring"] --> L05["05 Key Vault"] --> L06["06 Governance"]
  end
  subgraph D["Data"]
    L07["07 Azure SQL"] --> L08["08 Cosmos DB"] --> L09["09 Integration and analytics"]
  end
  subgraph A["Compute and application"]
    L10["10 VMs and batch"] --> L11["11 Containers"] --> L12["12 Serverless"] --> L13["13 Messaging and APIs"] --> L14["14 Cache, config, deploy"]
  end
  subgraph R["Resilience and network"]
    L15["15 High availability"] --> L16["16 Backup and DR"] --> L17["17 Hybrid and security"] --> L18["18 Load balancing"] --> L19["19 Migration"]
  end
  F --> G --> D --> A --> R --> C["20 Capstone, then revision"]
```

The order follows dependencies, not exam domains. Identity and networking come early because every later design uses them.

## Week by week

| Week | Lab                              | Hours | What you decide or build                                                       |
| ---- | -------------------------------- | ----- | ------------------------------------------------------------------------------ |
| 1    | 00 Azure foundations             | 4     | Subscription, resource groups, regions and zones, CLI, budget alert            |
| 1    | 01 Storage and lifecycle         | 7     | Redundancy, access tiers, lifecycle rules, data protection                     |
| 2    | 02 Entra ID and RBAC             | 7     | Users, groups, managed identities, role scopes, Conditional Access, PIM        |
| 3    | 03 VNet and private endpoint     | 8     | Subnets, NSGs, private endpoints, private DNS, service endpoints               |
| 4    | 04 Monitoring and alerts         | 5     | Log Analytics, diagnostic settings, Application Insights, alerts               |
| 4    | 05 Key Vault and secrets         | 4     | Secrets, keys, certificates, access from a managed identity                    |
| 5    | 06 Governance                    | 5     | Management groups, Policy, tags, locks, access reviews. **Checkpoint 1**       |
| 6    | 07 Relational data               | 7     | SQL Database, Managed Instance, SQL on a VM, tiers, scaling                    |
| 7    | 08 Cosmos DB                     | 6     | Partition keys, consistency levels, throughput models                          |
| 7    | 09 Integration and analytics     | 5     | Data Factory, Event Hubs, Stream Analytics, Databricks, Fabric. **Checkpoint 2** |
| 8    | 10 Virtual machines and batch    | 6     | VM sizes and disks, scale sets, Azure Batch                                    |
| 8    | 11 Containers                    | 6     | Container Instances, Container Apps, AKS, Container Registry                   |
| 9    | 12 Serverless and App Service    | 5     | Functions hosting plans, App Service, Logic Apps                               |
| 9    | 13 Messaging, events, and APIs   | 6     | Service Bus, Event Grid, Event Hubs, API Management                            |
| 10   | 14 Cache, configuration, deploy  | 4     | Managed Redis, App Configuration, deployment slots, pipelines                  |
| 10   | 15 High availability             | 5     | Zones, paired regions, composite SLA, database failover                        |
| 11   | 16 Backup and disaster recovery  | 6     | RPO and RTO, Azure Backup, Site Recovery. **Checkpoint 3**                     |
| 12   | 17 Hybrid network and security   | 7     | VPN Gateway, ExpressRoute, Virtual WAN, Firewall, hub and spoke                |
| 13   | 18 Load balancing and routing    | 5     | Load Balancer, Application Gateway, Front Door, Traffic Manager                |
| 13   | 19 Migration                     | 5     | Cloud Adoption Framework, Azure Migrate, database and bulk data moves          |
| 14   | 20 Capstone                      | 6     | Design the whole order platform on Azure and defend it. **Checkpoint 4**       |
| 14   | Revision                         | 4     | Weak topics from the checkpoints                                               |
| 15   | Revision and practice            | 12    | Timed practice assessments, tricky parts, exam sandbox                         |

## How one lab works

| Step | File                    | Share of time | What you do                                             |
| ---- | ----------------------- | ------------- | ------------------------------------------------------- |
| 1    | `concepts.md`           | 25%           | Read the pictures and the comparison tables             |
| 2    | `README.md` and `infra/` | 35%          | Deploy, verify, break, clean up                         |
| 3    | `tricky-parts.md`       | 10%           | Learn the details that separate two similar answers     |
| 4    | `design-walkthrough.md` | 15%           | Design a part of the order platform, then compare       |
| 5    | `practice-questions.md` | 15%           | Answer first, then open the explanation                 |

## Checkpoints

After each checkpoint, redo the practice questions of that block without notes.
Below 80%, repeat the tricky parts of the missed labs before moving on.

Book the exam when both are true:

- You score 80% or more on two separate runs of Microsoft's [practice assessment](https://aka.ms/AZ305-PA).
- You can explain why each wrong option is wrong, not only which one is right.

## Practice questions

Questions in this repository are original and written in the style of the exam. They are not copied from the exam:
sharing real exam questions breaks Microsoft's exam agreement and can cost you the certification.
Microsoft's practice assessment is the closest legitimate source, so use it from checkpoint 1 on.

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
