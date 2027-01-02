No secrets leaked and the overall story is right. There are two real mistakes, both in the same area we just covered, plus one root cause you never wrote down.

Real mistakes

```
┌───────────────────────────┬─────────────────────────────────┬──────────────────────────────────────────────────────────────────────────┐
│           Line            │             Problem             │                              Why it matters                              │
├───────────────────────────┼─────────────────────────────────┼──────────────────────────────────────────────────────────────────────────┤
│                           │                                 │ Authentication succeeded: you got a valid token. Authorization failed,   │
│ troubleshooting.md:118    │ "Entra ID authentication        │ because Azure RBAC found no data role. Exams test exactly this           │
│                           │ failed"                         │ difference. Suggested text: "Entra ID authentication succeeded, but      │
│                           │                                 │ Azure RBAC authorization failed: no role with blob dataActions."         │
├───────────────────────────┼─────────────────────────────────┼──────────────────────────────────────────────────────────────────────────┤
│                           │ Line 191 says echo $USER_ID →   │                                                                          │
│ troubleshooting.md:191 vs │ empty. Lines 196 and 202 say    │ These contradict each other. Only one can be true, so fix whichever is   │
│  :196 / :202              │ echo showed it was set          │ wrong.                                                                   │
│                           │ correctly                       │                                                                          │
└───────────────────────────┴─────────────────────────────────┴──────────────────────────────────────────────────────────────────────────┘
```

The missing root cause (section 4)

CONTAINER_ID was empty, and your notes never explain why. My explanation, which you can verify:

- az storage container show is a data-plane command. It returns blob service properties (name, metadata, properties), which include no ARM id field. So --query id returns nothing, and the variable is empty.
- Your fix, building the scope from az storage account show (ARM), is correct. The notes just don't say why it was needed.
- The ARM alternative is az storage container-rm show ... --query id.

To confirm, run the command without --query and see whether an id key appears.

Smaller issues

````
┌───────────┬───────────────────────────────────────┬────────────────────────────────────────────────────────────────────────────────────┐
│   Line    │                 Issue                 │                                     Suggestion                                     │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│           │ "--resource-group is not a valid      │ "Data-plane az storage container/blob commands identify the target by account      │
│ :66       │ parameter" is too broad. You use it   │ name. ARM commands (az storage account, az storage container-rm) take              │
│           │ yourself at :210                      │ --resource-group."                                                                 │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :144,     │ Section title calls the warning the   │ That warning is expected with --auth-mode key. The real symptom is "CONTAINER_ID   │
│ :161      │ failure                               │ is empty".                                                                         │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :183,     │ printenv vs echo is never explained   │ Lesson: printenv shows only exported variables. VAR=$(...) creates a shell         │
│ :185      │                                       │ variable, which echo shows and printenv doesn't.                                   │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :173–:179 │ The "Cause" heading contains context  │ Rename it to "Context" and add a real "Confirmed cause" (see above).               │
│           │ questions, not a cause                │                                                                                    │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :218      │ Verification describes the role       │ For this section, verification = echo "$CONTAINER_SCOPE" shows a full              │
│           │ assignment, not the variable problem  │ /subscriptions/.../containers/audit-exports path.                                  │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│           │ $USER_ID and $CONTAINER_SCOPE are     │ Add how they were set, e.g. USER_ID=$(az ad signed-in-user show --query id -o      │
│ :132–:137 │ used but never defined in this        │ tsv), or link to section 4.                                                        │
│           │ section                               │                                                                                    │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :84, :160 │ Error output is in ```bash fences     │ Use ```text, because it's output, not a script.                                    │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ :48, :60  │ Typos: "invalidS", "result was        │ —                                                                                  │
│           │ return"                               │                                                                                    │
├───────────┼───────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────┤
│ Sections  │                                       │ Section 2's lesson is the important one: "--auth-mode key works only because Owner │
│ 2–4       │ No Lesson sections                    │  has listKeys and Shared Key is enabled. It bypasses RBAC and hides missing data   │
│           │                                       │ roles."                                                                            │
└───────────┴───────────────────────────────────────┴────────────────────────────────────────────────────────────────────────────────────┘
````

Section 4 also happened before section 3's fix, since it builds the scope that section 3 uses. Reordering them would make the file read in the order things actually happened.
