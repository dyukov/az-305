# Practice questions

Original questions in the style of the exams, not taken from them. Answer all twelve before opening an explanation.

## Question 1

An Azure Functions app must read secrets from Key Vault. You must not store credentials, and you must minimize administration. What should you recommend?

- A. A service principal with a client secret
- B. A managed identity
- C. A shared access signature
- D. A user account without multifactor authentication

<details>
<summary>Answer</summary>

**B.** Azure creates and rotates the credential. A and D need a stored credential. Key Vault does not use C.

</details>

## Question 2

Administrators must hold the Owner role only while working on a task, for at most four hours, and a manager must approve. What should you recommend?

- A. Conditional Access
- B. Access reviews
- C. Privileged Identity Management
- D. Entra ID Protection

<details>
<summary>Answer</summary>

**C.** Time limits and approval on activation are what PIM does. A controls the sign-in. B checks access from time to time. D reacts to risk.

</details>

## Question 3

A user is Reader on a subscription and Contributor on one resource group in it. What can the user do in that resource group?

- A. Only read, because the subscription is the higher level
- B. Manage resources, but not give access to others
- C. Manage resources and give access to others
- D. Nothing, because the roles conflict

<details>
<summary>Answer</summary>

**B.** Assignments add up, so Contributor applies. Giving access needs Owner, User Access Administrator, or a similar role.

</details>

## Question 4

The only Owner of a subscription has left. You are Global Administrator of the tenant and cannot see the subscription. What should you do first?

- A. Create a new subscription
- B. Turn on access management for Azure resources for your account
- C. Assign yourself Contributor
- D. Restore the former employee's mailbox

<details>
<summary>Answer</summary>

**B.** This elevates you to User Access Administrator over all subscriptions, and then you can assign an Owner. C is not possible yet, because you have no rights there. Turn elevated access off afterward.

</details>

## Question 5

Twenty virtual machines need the same access to one storage account. The access must exist before the machines are created. You must minimize the number of role assignments. What should you recommend?

- A. A system-assigned identity on each machine
- B. One user-assigned identity for all machines
- C. The account key in a configuration file
- D. One service principal for each machine

<details>
<summary>Answer</summary>

**B.** One identity, one assignment, prepared in advance. A needs twenty assignments, and the identities do not exist before the machines.

</details>

## Question 6

A custom role has `Actions: *` and `NotActions: Microsoft.Compute/virtualMachines/delete`. A user has this role and Virtual Machine Contributor on the same resource group. Can the user delete a virtual machine there?

- A. Yes
- B. No

<details>
<summary>Answer</summary>

**A.** `NotActions` is not a deny. Virtual Machine Contributor grants the deletion, and the roles add up.

</details>

## Question 7

An online shop on Azure needs customers to register with an email address or a social account. Customers must be kept apart from employees. What should you recommend?

- A. Microsoft Entra External ID in an external tenant
- B. Guest users in the company tenant
- C. Microsoft Entra Domain Services
- D. A new Azure AD B2C tenant

<details>
<summary>Answer</summary>

**A.** It is made for customer sign-in and uses a separate tenant. B is for partners. C provides classic domain services to machines. D is the older product and is no longer sold to new customers, although old question banks still list it.

</details>

## Question 8

A company synchronizes users from an on-premises directory. Users must be able to sign in to cloud applications even when the on-premises network is down. You must minimize infrastructure. What should you recommend?

- A. Password hash synchronization
- B. Pass-through authentication
- C. Federation with AD FS
- D. A VPN with a second connection

<details>
<summary>Answer</summary>

**A.** Entra ID checks the password itself. B and C both depend on on-premises servers for every sign-in.

</details>

## Question 9

Users must use multifactor authentication when they sign in from outside the office. Inside the office a password is enough. What should you configure?

- A. PIM
- B. A Conditional Access policy with a named location
- C. Security defaults
- D. A custom Azure role

<details>
<summary>Answer</summary>

**B.** Location is a condition. C cannot be adjusted to a location. A and D do not control sign-in.

</details>

## Question 10

A GitLab pipeline deploys to Azure. The security team forbids stored secrets of any kind. What should you recommend?

- A. A service principal with a secret that rotates monthly
- B. A managed identity on GitLab's shared runners
- C. Workload identity federation
- D. A certificate stored as a pipeline variable

<details>
<summary>Answer</summary>

**C.** Azure trusts short-lived tokens issued by GitLab, so nothing is stored. A and D are stored credentials. B is impossible, because those runners are not your Azure resources.

</details>

## Question 11

**Goal:** a contractor may restart virtual machines in one resource group, and nothing more.

**Proposed solution:** assign Virtual Machine Contributor on the subscription.

Does the solution meet the goal?

- A. Yes
- B. No

<details>
<summary>Answer</summary>

**B.** The role allows far more than restarting, and the scope is too wide. A custom role with the read, start, and restart actions, assigned on the resource group, meets the goal.

</details>

## Question 12

Every three months, group owners must confirm that members still need access. Members who are not confirmed must be removed automatically. What should you recommend?

- A. A dynamic group
- B. Access reviews
- C. Azure Policy
- D. A Log Analytics alert

<details>
<summary>Answer</summary>

**B.** Access reviews repeat on a schedule, ask the owners, and can apply the result without help. A uses user attributes, not a decision by a person.

</details>

## Score

| Date | Score out of 12 | Questions to repeat |
| ---- | --------------- | ------------------- |
| ...  | ...             | ...                 |
