# 01 — Storage and lifecycle

## Status

Ready to start

## Learning objectives

By the end of this lab, I can:

- Choose a redundancy option from durability, availability, and cost requirements.
- Choose an access tier and explain what early deletion and rehydration cost me.
- Automate tiering with a lifecycle policy and predict when it acts.
- Explain why a subscription Owner can still be refused access to a blob.
- Recover an overwritten or deleted blob.

Exam objectives: storing unstructured data, balancing features, performance, and costs, and protection and durability.

## Scenario

The order platform keeps product images and uploads in S3. You are moving the images to Azure and adding daily order exports,
which finance reads for a month and must keep for seven years.

## Order of work

1. Read [concepts.md](concepts.md).
2. Do the exercises below.
3. Read [tricky-parts.md](tricky-parts.md).
4. Work through [design-walkthrough.md](design-walkthrough.md).
5. Answer [practice-questions.md](practice-questions.md).
6. Do the [administrator tasks](admin-tasks.md) for AZ-104.
7. Fill in [notes.md](notes.md) and [review.md](review.md) in your own words.

Allow 11 hours, split over two days: 7 for the lab and 4 for the administrator tasks.
The lifecycle policy needs up to 24 hours before its first run, so this account stays overnight. It holds only a few tiny files.

## Prerequisites

- Knowledge: resource groups and regions
- Tools: Azure CLI, Terraform 1.9 or later
- Azure permissions: Owner on the subscription, because exercise 2 assigns a role
- Previous labs: 00, or an existing subscription with a budget alert

## Resources and costs

| Resource                    | Purpose                | Cost consideration                                                              |
| --------------------------- | ---------------------- | ------------------------------------------------------------------------------- |
| Storage account, LRS        | Holds the lab blobs    | Billed by stored data and operations. A few small files should cost cents at most |
| Archived and cool test files | Show tier behavior    | Early deletion fees apply, but on a few bytes they are negligible               |
| Lifecycle policy            | Moves blobs automatically | The policy is free. The tier changes it makes are billed as operations       |

Check the [pricing page](https://azure.microsoft.com/pricing/details/storage/blobs/) for your region before uploading anything large.

## Exercises

Run the commands from `labs/01-storage-and-lifecycle/infra`.

### Exercise 1 — Deploy and inspect

**Task:** Deploy with the steps in [infra/README.md](infra/README.md), then read the account settings.

```bash
ACCOUNT=$(terraform output -raw storage_account_name)
SCOPE=$(terraform output -raw storage_account_id)
az storage account show --name "$ACCOUNT" \
  --query "{sku:sku.name, tier:accessTier, sharedKey:allowSharedKeyAccess, publicBlobs:allowBlobPublicAccess}"
```

**Expected result:** `Standard_LRS`, `Hot`, and `false` for both shared keys and public blobs.

**Verification:** Open the account in the portal and find the same four settings.

### Exercise 2 — Get refused, then fix it

**Task:** Upload a file as the account owner, before you hold any data role.

```bash
echo "order-1,29.90" > /tmp/orders.csv
az storage blob upload --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name daily/orders.csv --file /tmp/orders.csv
```

**Expected result:** The upload is refused with a permissions error.
Owner manages the account but does not include access to the data inside it.

Now give yourself a data role and repeat the upload. A new role can take several minutes to work.

```bash
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User \
  --role "Storage Blob Data Contributor" --scope "$SCOPE"
```

**Verification:** The same upload command now succeeds. Record the first error in [troubleshooting.md](troubleshooting.md).

### Exercise 3 — Archive a blob and try to read it

**Task:** Move the export to archive, then download it.

```bash
az storage blob set-tier --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name daily/orders.csv --tier Archive
az storage blob download --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name daily/orders.csv --file /tmp/restored.csv
```

**Expected result:** The download fails because the blob is archived. Archive is offline storage.

Bring back a readable copy while leaving the archived original alone:

```bash
az storage blob copy start --account-name "$ACCOUNT" --auth-mode login \
  --source-container order-exports --source-blob daily/orders.csv \
  --destination-container order-exports --destination-blob restored/orders.csv \
  --tier Hot --rehydrate-priority Standard
az storage blob show --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name restored/orders.csv \
  --query "{tier:properties.blobTier, status:properties.archiveStatus}"
```

**Verification:** The status shows a pending rehydration. Check again on day two, since standard priority can take up to 15 hours.

### Exercise 4 — Let the lifecycle policy work

**Task:** Upload a blob that matches the demo rule, and one that does not.

```bash
for name in demo/match.csv other/no-match.csv; do
  az storage blob upload --account-name "$ACCOUNT" --auth-mode login \
    --container-name order-exports --name "$name" --file /tmp/orders.csv
done
```

Check on day two:

```bash
az storage blob list --account-name "$ACCOUNT" --auth-mode login --container-name order-exports \
  --query "[].{name:name, tier:properties.blobTier}" -o table
```

**Expected result:** `demo/match.csv` is in `Cool` and `other/no-match.csv` is still in `Hot`.
A new policy can take up to 24 hours to start, so allow some extra time after that.

**Verification:** Explain which filter caused the difference.

### Exercise 5 — Recover an overwritten blob

**Task:** Overwrite a blob with bad data, then restore the earlier version.

```bash
echo "corrupted" > /tmp/bad.csv
az storage blob upload --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name other/no-match.csv --file /tmp/bad.csv --overwrite
az storage blob list --account-name "$ACCOUNT" --auth-mode login --container-name order-exports \
  --prefix other/ --include v --query "[].{version:versionId, current:isCurrentVersion}" -o table
```

Copy the older version ID from the table, then:

```bash
az storage blob download --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name other/no-match.csv --version-id "OLDER_VERSION_ID" --file /tmp/good.csv
az storage blob upload --account-name "$ACCOUNT" --auth-mode login \
  --container-name order-exports --name other/no-match.csv --file /tmp/good.csv --overwrite
```

**Expected result:** The current blob has the original content again, and the corrupted version stays in the history.

**Verification:** Download the current blob and compare it with `/tmp/orders.csv`.

## Results

| Check                              | Expected result                | Actual result |
| ---------------------------------- | ------------------------------ | ------------- |
| Account settings                   | LRS, Hot, no keys, no public   | Not tested    |
| Upload as Owner without data role  | Refused                        | Not tested    |
| Download from archive              | Refused                        | Not tested    |
| Rehydrated copy after 15 hours     | Hot and readable               | Not tested    |
| Lifecycle demo blob on day two     | Cool                           | Not tested    |
| Restored version                   | Original content               | Not tested    |

## Cleanup

Finish the day-two checks first, then follow the clean-up steps in [infra/README.md](infra/README.md).

Check that nothing is left. The output should be empty:

```bash
az group list --tag project=az-305 --query "[].name" -o tsv
```

## Completion checklist

- [ ] Exercises completed
- [ ] Results verified
- [ ] Design walkthrough done before reading the answer
- [ ] Practice questions scored
- [ ] Administrator tasks done and their resource group deleted
- [ ] Notes written
- [ ] Review questions answered
- [ ] Resources cleaned up
- [ ] Changes committed

## References

- [Storage redundancy](https://learn.microsoft.com/azure/storage/common/storage-redundancy)
- [Access tiers](https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview)
- [Rehydration from archive](https://learn.microsoft.com/en-us/azure/storage/blobs/archive-rehydrate-overview)
- [Lifecycle management](https://learn.microsoft.com/en-us/azure/storage/blobs/lifecycle-management-overview)
- [Immutable storage](https://learn.microsoft.com/azure/storage/blobs/immutable-storage-overview)
