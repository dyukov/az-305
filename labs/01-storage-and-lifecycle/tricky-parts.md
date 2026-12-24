# Tricky parts

## Archive does not work with zone redundancy

**Looks like:** GZRS plus archive is the safest and cheapest way to keep old data.

**Actually:** Archive works only with [LRS, GRS, and RA-GRS](https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview).

**Exam signal:** "archive" together with "availability zone". One of the two must go, or the data needs two accounts.

## GRS does not let you read the second region

**Looks like:** the data is in two regions, so the application can read either.

**Actually:** With GRS and GZRS the second copy is [unreadable until a failover](https://learn.microsoft.com/azure/storage/common/storage-redundancy). Only the RA- variants allow reading it at any time.

**Exam signal:** "read during a regional outage without administrative action" means RA-GRS or RA-GZRS.

## Owner cannot read the data

**Looks like:** Owner is the highest role, so it can do everything.

**Actually:** Owner manages the account. Reading blobs through Entra ID needs a data role such as Storage Blob Data Reader. Owners often seem to have access only because they can fetch the account key.

**Exam signal:** "minimum privilege" and "read blobs" point to a role with **Data** in its name.

## Cold and archive are not neighbors in behavior

**Looks like:** cold is almost archive.

**Actually:** Cold is online and answers in milliseconds. Archive is offline and needs hours.

**Exam signal:** "rarely accessed" and "available immediately" means cold. "Can wait a day" allows archive.

## A rehydrated blob can go straight back to archive

**Looks like:** once moved to hot, the blob stays hot.

**Actually:** Changing the tier [does not change the last modified time](https://learn.microsoft.com/en-us/azure/storage/blobs/archive-rehydrate-overview), so an age-based rule archives it again. Add the "days since last tier change" condition, or rehydrate by copying.

**Exam signal:** "the blob was restored yesterday and is archived again today".

## Lifecycle rules are not immediate

**Looks like:** a rule set to 0 days acts now.

**Actually:** A new or changed policy can take [up to 24 hours](https://learn.microsoft.com/en-us/azure/storage/blobs/lifecycle-management-overview) before its first run.

**Exam signal:** "must happen within minutes" rules out lifecycle management.

## When two actions match, the cheapest one wins

**Looks like:** the first rule in the list wins.

**Actually:** [Delete beats archive, and archive beats cool](https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-policy-structure). Order does not matter.

**Exam signal:** a policy with overlapping rules and the question "what happens to the blob?"

## Premium does not mean better at everything

**Looks like:** premium block blobs are hot storage, only faster.

**Actually:** They give low latency for many small operations, but have no access tiers and offer only LRS or ZRS.

**Exam signal:** "low latency" plus "geo-redundant" cannot be met by one premium account.
