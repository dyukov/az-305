# Design walkthrough

A design walkthrough goes from business requirements to a justified architecture. Nothing is deployed.
This is the skill AZ-305 tests: a paragraph of requirements, several services that could work, and one that fits best.

Try to fill in step 2 on paper before you read it.

## 1. Requirements

The order platform stores two kinds of files. Product images exist today in S3. Order exports are a new requirement invented for this exercise.

| Requirement                                                             | What it rules in or out                          |
| ----------------------------------------------------------------------- | ------------------------------------------------ |
| Images load quickly in the shop, all day                                | Hot tier. Archive is out                         |
| The shop keeps showing images when one zone fails                       | ZRS or GZRS. LRS is out                          |
| Images can be rebuilt from the supplier catalog if a region is lost     | Geo-redundancy is not worth paying for           |
| Finance reads an export often for 30 days, then almost never            | Tiering by age                                   |
| Exports are kept for 7 years. A restore may take one day                | Archive is allowed                               |
| Exports must survive the loss of a region                               | GRS or GZRS                                      |
| Nobody may alter or delete an export during those 7 years               | Immutable storage with a locked policy           |
| No shared passwords or keys                                             | Managed identity, account keys disabled          |

## 2. Decisions

| Decision              | Choice                          | Rejected option and why                                             |
| --------------------- | ------------------------------- | ------------------------------------------------------------------- |
| Number of accounts    | Two                             | One account has one redundancy setting, and these needs conflict    |
| Images: redundancy    | ZRS                             | LRS fails the zone requirement. GZRS pays for a copy nobody needs   |
| Images: tier          | Hot                             | Cool charges more for every read                                    |
| Exports: redundancy   | GRS                             | GZRS does not support archive, and that is where the savings are    |
| Exports: tiers        | Lifecycle: cool at 30 days, archive at 90 | Smart tier never reaches archive                          |
| Exports: protection   | Locked 7-year retention policy  | Soft delete and resource locks can be removed by an administrator   |
| Application access    | Managed identity with a data role | Account keys are shared secrets                                   |

## 3. Architecture

```mermaid
flowchart LR
  Shop["Shopper"] --> CDN["Front Door"] --> IMG
  Fn["Order function<br/>managed identity"] --> EXP
  Fin["Finance team<br/>Blob Data Reader"] --> EXP
  subgraph A1["Account 1: ZRS"]
    IMG[("product-images<br/>hot")]
  end
  subgraph A2["Account 2: GRS"]
    EXP[("order-exports<br/>hot, cool, archive<br/>locked for 7 years")]
  end
  EXP -. "asynchronous copy" .-> SEC[("Second region")]
```

## 4. Trade-offs accepted

- The newest exports can be lost in a region failure, because the second copy is written asynchronously.
- During a zone failure, exports may be unavailable until a failover. Finance can wait, the shop cannot.
- A locked retention policy cannot be undone. A mistake is stored for seven years as well.

## 5. Your turn

An auditor now needs any export from the last 7 years **within one minute**. Everything else stays the same. What changes?

<details>
<summary>Answer</summary>

Archive is out, because rehydration takes hours. Exports move to **cold** instead, which is online.

That removes the reason for choosing GRS over GZRS. If exports should also stay available when a zone fails, GZRS is now possible.
If not, GRS remains the cheaper choice.

The cost goes up: seven years of cold storage is more expensive than archive. That is the price of the one-minute requirement, and an architect should say so.

</details>
