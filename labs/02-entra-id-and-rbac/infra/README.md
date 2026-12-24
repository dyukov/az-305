# Infrastructure

Working directory for all commands: `labs/02-entra-id-and-rbac/infra`.

| Topic          | Value                                                                                       |
| -------------- | ------------------------------------------------------------------------------------------- |
| Resources      | Resource group, storage account, two containers, managed identity, custom role, two role assignments |
| Inputs         | `location` (default `northeurope`)                                                          |
| Authentication | Your Azure CLI sign-in. The subscription comes from `ARM_SUBSCRIPTION_ID`                   |
| State          | Local file in this directory, ignored by Git                                                |

## Deploy

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
az provider register --namespace Microsoft.Storage --wait
az provider register --namespace Microsoft.ManagedIdentity --wait
az provider register --namespace Microsoft.ContainerInstance --wait

terraform init
terraform apply
```

Expected result: 9 resources created, one of them the random name suffix.

## Clean up

First remove what the exercises created by hand, as described in the [lab](../README.md#cleanup). Then:

```bash
terraform destroy
az group exists --name rg-az305-lab02
```

Expected result: the last command prints `false`.
