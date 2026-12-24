# AWS to Azure map

Based on the services used by [serverless-order-platform](https://gitlab.com/a_dyukov/serverless-order-platform).
These are analogies to start from, not exact equivalents. The last column is what the exam cares about.

| In the project (AWS)       | Closest Azure service               | Lab | Important difference                                                                     |
| -------------------------- | ----------------------------------- | --- | ---------------------------------------------------------------------------------------- |
| S3 buckets                 | Blob Storage containers             | 01  | Redundancy is set on the storage account, not on each container                          |
| IAM roles and policies     | Entra ID, RBAC, managed identities  | 02  | Identity and permissions are separate systems. Roles are assigned at a scope and inherited |
| Security groups            | Network security groups             | 03  | Attached to a subnet or a network interface, with allow and deny rules                   |
| CloudWatch                 | Azure Monitor and Log Analytics     | 04  | Resource logs are not collected until you add a diagnostic setting                       |
| SSM Parameter Store        | App Configuration and Key Vault     | 05, 14 | Settings and secrets belong in two different services                                 |
| DynamoDB                   | Cosmos DB for NoSQL                 | 08  | Five consistency levels, and the change feed plays the role of DynamoDB Streams          |
| Lambda                     | Azure Functions                     | 12  | The hosting plan decides scaling, cold starts, and network access                        |
| SQS queues and DLQs        | Service Bus queues                  | 13  | The dead-letter queue is built in. Sessions give ordering                                |
| EventBridge                | Event Grid                          | 13  | For event notifications. High-volume streams go to Event Hubs                            |
| SNS topics                 | Service Bus topics or Event Grid    | 13  | Choose by delivery needs: ordered business messages or lightweight events                |
| API Gateway                | API Management                      | 13  | A larger product with policies, products, and a developer portal                         |
| Terraform                  | Terraform with the azurerm provider | All | Resources must belong to a resource group                                                |

## Target picture

This is where the capstone in lab 20 ends up. Each lab adds one part.

```mermaid
flowchart LR
  U["Shopper"] --> FD["Front Door<br/>lab 18"]
  FD --> API["API Management<br/>lab 13"]
  API --> FN["Functions<br/>lab 12"]
  FN --> DB[("Cosmos DB<br/>lab 08")]
  FD --> IMG[("Blob: product images<br/>lab 01")]
  DB -- "change feed" --> OUT["Outbox function"]
  OUT --> SB["Service Bus topic<br/>lab 13"]
  SB --> W1["Payment worker"]
  SB --> W2["Inventory worker"]
  SB --> W3["Fulfillment worker"]
  SB --> W4["Notification worker"]
  FN -. "managed identity, lab 02" .-> KV["Key Vault<br/>lab 05"]
  FN -. "telemetry" .-> MON["Azure Monitor<br/>lab 04"]
```
