# Practice questions

Original questions in the style of the exam, not taken from it. Answer all twelve before opening an explanation.
For more, use Microsoft's [practice assessment](https://aka.ms/AZ305-PA).

## Question 1

You store compliance documents in Blob Storage. They are read about once in five years, and a restore may take 24 hours.
The data must survive the loss of an Azure region. You must minimize cost. What should you recommend?

- A. ZRS with the archive tier
- B. GRS with the archive tier
- C. GZRS with the archive tier
- D. GRS with the cold tier

<details>
<summary>Answer</summary>

**B.** GRS survives a region failure and supports archive. A and C are impossible, because archive does not support zone redundancy. D works but costs more to store, and nothing requires fast reads.

</details>

## Question 2

A web application reads images from a storage account. Reads must continue during a regional outage without any administrator action, and also when a single zone fails in the primary region. What should you recommend?

- A. ZRS
- B. GRS
- C. GZRS
- D. RA-GZRS

<details>
<summary>Answer</summary>

**D.** The zone requirement needs a Z option, and reading the second region without a failover needs RA. GZRS has the copy but keeps it unreadable until failover. The application must also be written to use the secondary endpoint.

</details>

## Question 3

A blob is archived by a rule that acts 90 days after the last modification. An operator changes its tier to hot. The next day it is archived again. The operator must keep using in-place rehydration. What should you change?

- A. Use high-priority rehydration
- B. Add a condition for days since the last tier change
- C. Enable versioning
- D. Change the account's default tier to hot

<details>
<summary>Answer</summary>

**B.** Changing the tier does not update the last modified time, so the rule still matches. The extra condition keeps the blob online for a set number of days. A only makes rehydration faster. C and D do not affect the rule.

</details>

## Question 4

An analyst must download blobs from one container with their Entra ID account. The storage account has shared key access disabled. You must follow least privilege. Which role should you assign, scoped to the container?

- A. Owner
- B. Reader
- C. Storage Account Contributor
- D. Storage Blob Data Reader

<details>
<summary>Answer</summary>

**D.** Only a data role grants access to blob contents through Entra ID. A, B, and C are about managing or viewing the resource.

</details>

## Question 5

A regulator requires that transaction records cannot be changed or deleted by anyone, including administrators, for five years. What should you recommend?

- A. A resource lock of type CanNotDelete on the storage account
- B. Soft delete with the longest retention period
- C. A locked time-based retention policy
- D. An Azure Policy that denies delete operations

<details>
<summary>Answer</summary>

**C.** A locked time-based policy stores the data as write once, read many, and it cannot be removed. The other options can be reversed by a sufficiently privileged administrator. A resource lock also protects the account, not the blobs in it.

</details>

## Question 6

Medical scans are opened about once a year. When a doctor needs one, it must open within seconds. You must minimize storage cost. Which tier should you recommend?

- A. Hot
- B. Cool
- C. Cold
- D. Archive

<details>
<summary>Answer</summary>

**C.** Cold is the cheapest tier that is still online. Archive is cheaper but takes hours.

</details>

## Question 7

A storage account uses ZRS. Nobody can predict which blobs will be read, and the team does not want to maintain rules. You must reduce storage cost while keeping all data online. What should you recommend?

- A. Smart tier
- B. A lifecycle policy based on last modified time
- C. The archive tier
- D. Premium block blobs

<details>
<summary>Answer</summary>

**A.** Smart tier follows actual access, needs no rules, and requires the zone redundancy this account already has. B would move blobs that are still being read. C is offline and unsupported on ZRS. D raises the cost.

</details>

## Question 8

A lifecycle policy has two enabled rules. Rule 1 moves blobs to cool 30 days after modification. Rule 2 deletes blobs 30 days after modification. A blob matches both and was last modified 40 days ago. What happens?

- A. It moves to cool, because rule 1 comes first
- B. It is deleted
- C. Nothing, because the rules conflict
- D. It moves to cool and is deleted 30 days later

<details>
<summary>Answer</summary>

**B.** When several actions apply, the cheapest one is used, and deletion is the cheapest. Rule order has no effect.

</details>

## Question 9

You move a blob to archive and delete it 45 days later. Soft delete is disabled. What are you charged for the early deletion?

- A. Nothing
- B. 45 days of archive storage
- C. 135 days of archive storage
- D. 180 days of hot storage

<details>
<summary>Answer</summary>

**C.** Archive has a 180-day minimum. You pay for the 135 days that remain, at the archive price.

</details>

## Question 10

A supplier without an account in your tenant must upload files to one container during the next eight hours. Shared key access is disabled on the storage account. What should you recommend?

- A. An account SAS
- B. A service SAS with a stored access policy
- C. A user delegation SAS
- D. The secondary account key

<details>
<summary>Answer</summary>

**C.** It is signed with Entra ID credentials, so it works with shared keys disabled, and it can be limited to one container, to write access, and to eight hours. A, B, and D all depend on the account key.

</details>

## Question 11

A data engineering team runs Spark jobs over 200 TB of files. They need to rename folders quickly and set permissions on individual folders. What should you recommend?

- A. Blob Storage with blob index tags
- B. A storage account with hierarchical namespace enabled
- C. Azure Files on SSD
- D. Table Storage

<details>
<summary>Answer</summary>

**B.** Hierarchical namespace turns Blob Storage into Data Lake Storage, with real folders and folder-level access control lists. In a flat namespace, folders are only name prefixes, so renaming one means copying every blob.

</details>

## Question 12

**Goal:** protect blobs so that a script that overwrites many of them by mistake can be undone.

**Proposed solution:** change the account from LRS to GRS.

Does the solution meet the goal?

- A. Yes
- B. No

<details>
<summary>Answer</summary>

**B.** Overwrites are replicated to the second region too. Versioning or point-in-time restore meets the goal.

</details>

## Score

| Date | Score out of 12 | Questions to repeat |
| ---- | --------------- | ------------------- |
| ...  | ...             | ...                 |
