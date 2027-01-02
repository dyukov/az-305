# Practice questions

Original questions in the style of the exam, not taken from it.

## Question 1

Finance needs separate invoices for production and development. What should you separate?

- A. Resource groups
- B. Subscriptions
- C. Tenants
- D. Regions

<details>
<summary>B</summary>

**B.** The subscription is the natural billing boundary. Resource groups can be filtered in a cost report, but share one bill. Separate tenants would also split users and add work.

</details>

## Question 2

Twelve subscriptions must allow resources only in European regions, including subscriptions added later. You must minimize administrative effort. What should you recommend?

- A. A policy assigned to each subscription
- B. A policy assigned to a management group that contains the subscriptions
- C. A tag on each subscription
- D. A custom role without write permission outside Europe

<details>
<summary>Answer</summary>

**B.** The assignment is inherited, also by subscriptions that join the group later. A works but must be repeated. C enforces nothing. D fails because roles do not evaluate regions.

</details>

## Question 3

A resource group in North Europe contains a virtual network in West Europe. You delete the resource group. What happens to the network?

- A. It is deleted
- B. It stays, because it is in another region
- C. The deletion fails
- D. It moves to a default group

<details>
<summary>Answer</summary>

**A.** A group is a lifecycle boundary, whatever the region of its contents.

</details>

## Question 4

**Goal:** development virtual machines must be turned off when monthly spending reaches the limit.

**Proposed solution:** create a budget with an email alert at 100%.

Does the solution meet the goal?

- A. Yes
- B. No

<details>
<summary>Answer</summary>

**B.** The alert only informs. To act, the budget must call an action group that runs automation, for example a runbook that stops the machines.

</details>

## Question 5

A workload must survive the loss of one data center with no change of region. What should you use?

- A. A paired region
- B. Availability zones
- C. A second resource group
- D. A management group

<details>
<summary>Answer</summary>

**B.** Zones are physically separate locations inside one region. A changes the region. C and D are management boundaries and have no effect on availability.

</details>

## Question 6

Costs must be reported for each cost center. Resource groups carry a `costCenter` tag, but the resources in them do not. You must minimize manual work. What should you recommend?

- A. Nothing, because resources inherit the tag
- B. An Azure Policy that applies the group's tag to its resources
- C. A resource lock on each group
- D. One subscription for each resource

<details>
<summary>Answer</summary>

**B.** A policy can add the tag to new resources, and a remediation task fixes existing ones. A is the common misunderstanding.

</details>

## Score

| Date       | Score out of 6 | Questions to repeat |
| ---------- | -------------- | ------------------- |
| 2027.01.01 | 6              |                     |
