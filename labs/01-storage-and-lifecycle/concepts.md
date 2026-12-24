# Concepts

## Where a file lives

```mermaid
flowchart LR
  S["Subscription"] --> RG["Resource group"] --> SA["Storage account<br/>sets redundancy, network, keys"]
  SA --> C1["Container<br/>product-images"] --> B1["Blob<br/>sku-1.jpg"]
  SA --> C2["Container<br/>order-exports"] --> B2["Blob<br/>daily/orders.csv<br/>has its own tier"]
```

The level matters. **Redundancy belongs to the account. The tier belongs to the blob.**
Two data sets that need different redundancy therefore need two storage accounts.

## Which kind of storage

| Need                                             | Choose                                     |
| ------------------------------------------------ | ------------------------------------------ |
| Images, exports, backups, any object over HTTP   | Blob Storage                               |
| Analytics over files, with folder-level permissions | Data Lake Storage (Blob with hierarchical namespace) |
| A shared drive for servers over SMB or NFS       | Azure Files                                |
| A disk for one virtual machine                   | Managed disks                              |
| A simple, cheap message queue                    | Queue Storage. Richer needs go to Service Bus |

## Redundancy: what failure do you want to survive?

![Copies of data in LRS, ZRS, GRS, and GZRS](diagrams/redundancy.svg)

| Option | Survives a zone failure | Survives a region failure | Durability, nines a year | Archive tier |
| ------ | ----------------------- | ------------------------- | ------------------------ | ------------ |
| LRS    | No                      | No                        | 11                       | Yes          |
| ZRS    | Yes                     | No                        | 12                       | **No**       |
| GRS    | After failover          | After failover            | 16                       | Yes          |
| GZRS   | Yes                     | After failover            | 16                       | **No**       |

Add **RA-** (RA-GRS, RA-GZRS) when the application must read from the second region *without* a failover.
The second copy is written asynchronously, so a region failure can lose the most recent writes.

```mermaid
flowchart TD
  Q1{"Must survive losing<br/>a whole region?"}
  Q1 -- No --> Q2{"Must keep working when<br/>one zone fails?"}
  Q2 -- No --> LRS["LRS"]
  Q2 -- Yes --> ZRS["ZRS"]
  Q1 -- Yes --> Q3{"Must also keep working<br/>when one zone fails?"}
  Q3 -- No --> GRS["GRS"]
  Q3 -- Yes --> GZRS["GZRS"]
  GRS --> Q4{"Read from the second region<br/>without a failover?"}
  GZRS --> Q4
  Q4 -- Yes --> RA["Use the RA- variant"]
```

## Access tiers: how often do you read it?

| Tier    | Storage price | Read price | Minimum stay | First byte                |
| ------- | ------------- | ---------- | ------------ | ------------------------- |
| Hot     | Highest       | Lowest     | None         | Milliseconds              |
| Cool    | Lower         | Higher     | 30 days      | Milliseconds              |
| Cold    | Lower still   | Higher     | 90 days      | Milliseconds              |
| Archive | Lowest        | Highest    | 180 days     | **Hours, up to 15**       |

Leaving a tier before its minimum stay costs the remaining days.

**Smart tier** moves blobs between hot, cool, and cold by actual use. It needs a zone-redundant account and never uses archive.
Choose it when access is unpredictable and nobody wants to maintain rules.

## Lifecycle policy: tiering by rule

This is the rule the lab deploys for `order-exports/daily/`.

```mermaid
flowchart LR
  H["Hot<br/>day 0"] -- "30 days" --> C["Cool"]
  C -- "90 days" --> A["Archive"]
  A -- "2,555 days" --> D["Deleted"]
  A -. "never automatic:<br/>you must rehydrate" .-> H
```

## Data protection: what went wrong?

| Accident or threat                          | Protection                                   |
| ------------------------------------------- | -------------------------------------------- |
| Someone deleted a blob or a container       | Soft delete                                  |
| Someone overwrote a blob                    | Versioning                                   |
| A bad job changed thousands of blobs        | Point-in-time restore                        |
| Nobody may change it, not even an admin     | Immutable storage with a locked policy       |
| A data center, zone, or region failed       | Redundancy                                   |

Redundancy is not a backup. A deletion is replicated to every copy.

## Who may read a blob?

| Method              | Use it when                                                        |
| ------------------- | ------------------------------------------------------------------ |
| Entra ID and RBAC   | Default choice for people and applications                         |
| User delegation SAS | An outsider needs limited, temporary access. Signed with Entra ID  |
| Account or service SAS | Only when a user delegation SAS is not possible. Signed with the account key |
| Account key         | Avoid. It gives full access and does not say who used it           |

## Coming from AWS

| AWS                     | Azure                         | Important difference                                     |
| ----------------------- | ----------------------------- | -------------------------------------------------------- |
| S3 bucket               | Container in a storage account | The account name is globally unique, not the container  |
| S3 Intelligent-Tiering  | Smart tier                    | Smart tier needs zone redundancy and has no archive step |
| S3 Lifecycle            | Lifecycle management policy   | One policy for each account, containing many rules       |
| Presigned URL           | User delegation SAS           | Signed with an Entra ID key instead of an IAM identity   |
| S3 Object Lock          | Immutable storage             | Set on a container or on versions                        |
| Cross-region replication | GRS, or object replication   | With GRS you do not choose rules or a target bucket      |
