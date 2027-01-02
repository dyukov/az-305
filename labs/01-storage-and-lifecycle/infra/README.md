# Infrastructure

Working directory for all commands: `labs/01-storage-and-lifecycle/infra`.

| Topic          | Value                                                                                     |
| -------------- | ----------------------------------------------------------------------------------------- |
| Resources      | Resource group, storage account, two containers, lifecycle policy                         |
| Inputs         | `location` (default `northeurope`), `replication_type` (default `LRS`)                    |
| Authentication | Your Azure CLI sign-in. The subscription comes from `ARM_SUBSCRIPTION_ID`                 |
| State          | Local file in this directory, ignored by Git                                              |

## Deploy

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
az provider register --namespace Microsoft.Storage --wait

terraform init
terraform plan
terraform apply
```

Expected result: 6 resources created, one of them the random name suffix.

## Clean up

```bash
terraform destroy
az group exists --name rg-az305-lab01
```

Expected result: the last command prints `false`.
