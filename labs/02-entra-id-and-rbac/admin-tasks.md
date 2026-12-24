# Administrator tasks

Hands-on AZ-104 practice for identity. Allow 3 hours. Everything here is free.

Use a tenant you own, not a company tenant. Try each task from its goal first.

## Task 1 — Create a user who must change the password

**Verify:** the user appears in Entra ID, and the first sign-in asks for a new password.

<details>
<summary>Solution</summary>

```bash
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
read -rsp "Temporary password: " PW; echo
az ad user create --display-name "Lab Admin Task" --user-principal-name "lab-task@$DOMAIN" \
  --password "$PW" --force-change-password-next-sign-in true
az ad user show --id "lab-task@$DOMAIN" --query "{name:displayName, id:id}"
```

In the portal, set the user's job title, department, and **usage location**. Licenses cannot be assigned without a usage location.

</details>

## Task 2 — Invite a guest

Invite a second email address of your own as a guest.

**Verify:** the user type shows as Guest after the invitation.

<details>
<summary>Solution</summary>

Portal: **Microsoft Entra ID**, **Users**, **New user**, **Invite external user**.

The guest signs in with their existing account. Your tenant stores no password for them. Guests can receive Azure roles like any other user.

</details>

## Task 3 — Find out what someone can do

List every assignment of one user, including those that come through groups.

**Verify:** compare the result with **Check access** on the subscription's Access control page.

<details>
<summary>Solution</summary>

```bash
az role assignment list --assignee "lab-task@$DOMAIN" --all --include-groups \
  --query "[].{role:roleDefinitionName, scope:scope}" -o table
```

An empty list is correct for a new user.

</details>

## Task 4 — Look at self-service password reset

Find the setting that turns it on for one group.

**Verify:** you can name the three choices and how many methods a user must provide.

<details>
<summary>Solution</summary>

Portal: **Microsoft Entra ID**, **Password reset**. The choices are None, Selected, and All. Selected takes one group. You then require one or two authentication methods.

Administrators follow a stricter fixed rule with two methods. Part of this feature needs a paid license, so some options may be gray. Writing the new password back to an on-premises directory needs [P1 or P2](https://learn.microsoft.com/en-us/entra/fundamentals/licensing).

</details>

## Know, without building

| Topic                 | What to remember                                                                                     |
| --------------------- | ---------------------------------------------------------------------------------------------------- |
| Dynamic groups        | Membership follows a rule on user attributes. You cannot add someone by hand                          |
| Group types           | Security groups give access. Microsoft 365 groups add a mailbox and shared files                     |
| Licenses              | Assign them to a group to avoid doing it for each person                                             |
| Administrative units  | Limit an Entra role to a part of the tenant, such as one country's help desk                         |
| Deleted users         | Can be restored for 30 days                                                                          |
| Role assignment limit | [5,000 for each subscription](https://learn.microsoft.com/azure/role-based-access-control/troubleshoot-limits). Use groups to stay below it. Older material says 2,000 or 4,000 |

## Cleanup

```bash
az ad user delete --id "lab-task@$DOMAIN"
```

Remove the guest in the portal as well.
