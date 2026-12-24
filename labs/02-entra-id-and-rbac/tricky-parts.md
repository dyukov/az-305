# Tricky parts

## Global Administrator is not Owner

**Looks like:** the highest administrator can open every resource.

**Actually:** Entra roles and Azure roles [do not overlap by default](https://learn.microsoft.com/en-us/azure/role-based-access-control/rbac-and-directory-admin-roles). A Global Administrator can switch on elevated access, which gives User Access Administrator over all subscriptions.

**Exam signal:** "the only Owner left the company". The answer is a Global Administrator who elevates access.

## NotActions is not a deny

**Looks like:** a role with delete in `NotActions` stops the person from deleting.

**Actually:** `NotActions` only removes something from *that role*. A second role can still give it.

**Exam signal:** a user with two roles and the question "can the user delete it?" Add the roles together.

## Contributor cannot give access, but may still reach the data

**Looks like:** Contributor has no data role, so the blobs are safe.

**Actually:** Contributor can list the account keys, and a key opens everything. Disable shared key access to close that door.

**Exam signal:** "prevent users with the Contributor role from reading blobs".

## Access through a group can lag for hours with managed identities

**Looks like:** adding a managed identity to a group works as fast as for a person.

**Actually:** Tokens for managed identities are [cached for about 24 hours](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/managed-identity-best-practice-recommendations). Assign the role directly to a user-assigned identity if the delay matters.

**Exam signal:** "the identity was added to the group an hour ago and still has no access".

## Deleting an identity leaves its assignments

**Looks like:** deleting a resource with a system-assigned identity cleans up everything.

**Actually:** The identity goes, the role assignments stay as "Identity not found" and count toward the limit for the subscription.

**Exam signal:** "unknown principals" in the access list.

## Conditional Access, PIM, and access reviews answer different questions

| The requirement says                         | Answer             |
| -------------------------------------------- | ------------------ |
| Under which *conditions* may someone sign in | Conditional Access |
| For how *long* is someone an administrator   | PIM                |
| Does someone *still need* this access        | Access reviews     |

**Exam signal:** "just in time", "time-bound", and "approval to activate" always mean PIM.

## Custom roles stop at the management group for data

**Looks like:** one custom data role at the management group covers all subscriptions.

**Actually:** A custom role with `DataActions` [cannot be assigned at management group scope](https://learn.microsoft.com/azure/role-based-access-control/troubleshooting). Use subscriptions as assignable scopes.

**Exam signal:** "custom role", "read blobs", and "all subscriptions" in one question.
