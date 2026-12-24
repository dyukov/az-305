# Azure Learning

Hands-on AZ-104 and AZ-305 preparation.

## Goals

- Understand Azure administration through practical exercises.
- Reproduce infrastructure with Terraform.
- Explain architectural trade-offs.
- Apply relevant findings to the e-commerce platform.

## Environment

- Windows with Ubuntu WSL
- VS Code connected to WSL
- Git
- Azure CLI
- Terraform

## Setup

See docs/setup.md.

## Study plan

- [Study plan](docs/study-plan.md): estimate, order, and weekly schedule.
- [Exam map](docs/exam-map.md): every AZ-104 and AZ-305 objective and its lab.
- [AWS to Azure map](docs/aws-azure-map.md): the order platform, service by service.

## Labs

| Lab | Topic                                                         | Status         |
| --- | ------------------------------------------------------------- | -------------- |
| 00  | Azure foundations                                             | Planned        |
| 01  | [Storage and lifecycle](labs/01-storage-and-lifecycle/README.md) | Ready to start |
| 02  | Entra ID and RBAC                                             | Planned        |
| 03  | VNet and private endpoint                                     | Planned        |
| 04  | Monitoring and alerts                                         | Planned        |

Labs 05 to 20 are listed in the [study plan](docs/study-plan.md).

## Lab structure

```text
labs/01-storage-and-lifecycle/
├── README.md               Objectives, exercises, results, cleanup
├── concepts.md             Pictures and comparison tables
├── admin-tasks.md          AZ-104 practice, only in labs that cover it
├── tricky-parts.md         Details that separate two similar answers
├── design-walkthrough.md   From requirements to an architecture
├── practice-questions.md   Exam-style questions with explanations
├── notes.md                My own explanations
├── review.md               My answers and corrections
├── troubleshooting.md      What broke and how I fixed it
├── diagrams/               Images, when Mermaid is not enough
└── infra/                  Terraform for this lab only
```

Start a new lab by copying `templates/lab`.

## Workflow

1. Read the lab objectives and prerequisites.
2. Confirm the Azure subscription.
3. Review resource costs and cleanup.
4. Deploy.
5. Verify expected behavior.
6. Perform the troubleshooting exercise.
7. Record findings.
8. Destroy the resources the same day and check that nothing is left.

## Conventions

- One independent Terraform root per lab.
- Never commit credentials, state, or deployment plans.
- Commit provider lock files.
- Record observed results separately from expectations.
