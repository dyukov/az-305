# Administrator tasks

Hands-on AZ-104 practice for storage. Allow 4 hours.

These tasks use their own resource group, so you can delete everything the same day while the main lab waits for its lifecycle policy.
Shared keys stay enabled here on purpose, because AZ-104 asks about keys and the signatures made from them.

Try each task from its goal first. Open the solution only when you are stuck, then repeat the task once in the portal.

## Setup

```bash
RG=rg-az305-lab01-admin
LOC=northeurope
SRC=staz305src$RANDOM$RANDOM
DST=staz305dst$RANDOM$RANDOM
az group create --name $RG --location $LOC --tags project=az-305 lab=01-admin
for a in $SRC $DST; do
  az storage account create --name $a --resource-group $RG --location $LOC \
    --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false
done
KEY=$(az storage account keys list --account-name $SRC --resource-group $RG --query "[0].value" -o tsv)
echo "hello" > /tmp/hello.txt
```

## Task 1 — Give read access that you can take back

Create a container `docs` with one file. Produce a link that allows reading for one hour, and that you can cancel without changing the account key.

**Verify:** the link downloads the file with `curl`. After you delete the policy, the same link is refused.

<details>
<summary>Solution</summary>

A stored access policy lives on the container. A signature that refers to it stops working when the policy is removed.

```bash
az storage container create --account-name $SRC --account-key "$KEY" --name docs
az storage blob upload --account-name $SRC --account-key "$KEY" --container-name docs --name hello.txt --file /tmp/hello.txt
az storage container policy create --account-name $SRC --account-key "$KEY" --container-name docs \
  --name partner-read --permissions r --expiry $(date -u -d "+1 hour" +%Y-%m-%dT%H:%MZ)
SAS=$(az storage blob generate-sas --account-name $SRC --account-key "$KEY" --container-name docs \
  --name hello.txt --policy-name partner-read --https-only -o tsv)
curl "https://$SRC.blob.core.windows.net/docs/hello.txt?$SAS"

az storage container policy delete --account-name $SRC --account-key "$KEY" --container-name docs --name partner-read
curl "https://$SRC.blob.core.windows.net/docs/hello.txt?$SAS"
```

The change can take up to 30 seconds to apply.

</details>

## Task 2 — Rotate a key without downtime

An application uses key 1. Replace key 1 without interrupting it.

**Verify:** the value of key 1 is different, and key 2 is the same as before.

<details>
<summary>Solution</summary>

Move the application to key 2 first. Only then renew key 1. That is why there are two keys.

```bash
az storage account keys renew --account-name $SRC --resource-group $RG --key primary
KEY=$(az storage account keys list --account-name $SRC --resource-group $RG --query "[0].value" -o tsv)
```

Renewing a key also cancels every account and service signature that was signed with it.

</details>

## Task 3 — Create a file share and recover it

Create a 5 GiB file share `team`, upload a file, take a snapshot, and turn on soft delete for shares with 7 days of retention.

**Verify:** the snapshot is listed next to the share, and soft delete shows as enabled.

<details>
<summary>Solution</summary>

```bash
az storage share-rm create --storage-account $SRC --resource-group $RG --name team --quota 5
az storage file upload --account-name $SRC --account-key "$KEY" --share-name team --source /tmp/hello.txt
az storage share snapshot --account-name $SRC --account-key "$KEY" --name team
az storage share list --account-name $SRC --account-key "$KEY" --include-snapshots -o table
az storage account file-service-properties update --account-name $SRC --resource-group $RG \
  --enable-delete-retention true --delete-retention-days 7
```

A snapshot restores single files or a whole share. Soft delete protects against deleting the share itself.

</details>

## Task 4 — Replicate one container to another account

Copy every new blob from `docs` in the first account to `docs-copy` in the second.

**Verify:** a file uploaded to `docs` appears in `docs-copy` after a few minutes.

<details>
<summary>Solution</summary>

Versioning is needed on both accounts, and the change feed on the source.

```bash
az storage account blob-service-properties update --account-name $SRC --resource-group $RG \
  --enable-versioning true --enable-change-feed true
az storage account blob-service-properties update --account-name $DST --resource-group $RG --enable-versioning true
az storage container-rm create --storage-account $DST --resource-group $RG --name docs-copy

SRC_ID=$(az storage account show --name $SRC --resource-group $RG --query id -o tsv)
DST_ID=$(az storage account show --name $DST --resource-group $RG --query id -o tsv)
az storage account or-policy create --account-name $DST --resource-group $RG \
  --source-account "$SRC_ID" --destination-account "$DST_ID" \
  --source-container docs --destination-container docs-copy
```

The policy is created on the destination first. The source must then get the same policy with the same IDs:

```bash
az storage account or-policy show --account-name $DST --resource-group $RG \
  --policy-id $(az storage account or-policy list --account-name $DST --resource-group $RG --query "[0].policyId" -o tsv) \
  | az storage account or-policy create --account-name $SRC --resource-group $RG --policy "@-"

az storage blob upload --account-name $SRC --account-key "$KEY" --container-name docs --name new.txt --file /tmp/hello.txt
```

</details>

## Task 5 — Close the account to the internet

Allow only your own public address to reach the first account.

**Verify:** you can still list blobs from your computer. The portal's Networking page shows selected networks only.

<details>
<summary>Solution</summary>

Add your address before you change the default, or you lock yourself out for a moment.

```bash
MYIP=$(curl -s https://api.ipify.org)
az storage account network-rule add --account-name $SRC --resource-group $RG --ip-address $MYIP
az storage account update --name $SRC --resource-group $RG --default-action Deny
az storage blob list --account-name $SRC --account-key "$KEY" --container-name docs -o table
```

The firewall protects the data, not the management of the account. You can still change settings from anywhere.

</details>

## Task 6 — Move data with AzCopy and Storage Explorer

Upload a folder with [AzCopy](https://learn.microsoft.com/en-us/azure/storage/common/storage-use-azcopy-v10), then find the files in Storage Explorer.

**Verify:** running the `sync` command a second time transfers nothing.

<details>
<summary>Solution</summary>

```bash
mkdir -p /tmp/batch && for i in 1 2 3; do echo $i > /tmp/batch/$i.txt; done
SAS=$(az storage container generate-sas --account-name $SRC --account-key "$KEY" --name docs \
  --permissions rcwl --expiry $(date -u -d "+1 hour" +%Y-%m-%dT%H:%MZ) --https-only -o tsv)
azcopy sync "/tmp/batch" "https://$SRC.blob.core.windows.net/docs/batch?$SAS" --recursive
```

`azcopy copy` always transfers. `azcopy sync` compares first, and with `--delete-destination=true` it also removes files that no longer exist at the source.

</details>

## Know, without building

| Topic                               | What to remember                                                                                         |
| ----------------------------------- | -------------------------------------------------------------------------------------------------------- |
| Signing in to a file share over SMB | Identity comes from on-premises AD DS, Entra Domain Services, or [Entra Kerberos](https://learn.microsoft.com/azure/storage/files/storage-files-active-directory-overview). One source for each account |
| Permissions on a file share         | Two layers: an Azure role opens the share, then Windows permissions decide on folders and files          |
| Encryption                          | Always on. The choice is who holds the key: Microsoft, or you in Key Vault                               |
| Object replication and archive      | [They do not mix](https://learn.microsoft.com/en-us/azure/storage/blobs/object-replication-overview). Replication fails for a blob moved to archive on either side |
| Object replication or GRS           | Object replication lets you choose containers and the target region. GRS copies the whole account        |

## Cleanup

Do this the same day.

```bash
az group delete --name $RG --yes
az group exists --name $RG
```

**Expected result:** the last command prints `false`.
