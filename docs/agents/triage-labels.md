# Triage Labels

The skills speak in terms of five canonical triage states. This file maps those states to the actual label strings used in this repo's issue tracker.

| Canonical triage state (upstream) | Label in this repo | Meaning |
| --------------------------------- | ------------------ | ---------------------------------------- |
| `needs-triage`                    | `needs-triage`     | Maintainer needs to evaluate this issue  |
| `needs-info`                      | `needs-info`       | Waiting on reporter for more information |
| `ready-for-agent`                 | `ready-for-agent`  | Fully specified, ready for an autonomous agent run |
| `ready-for-human`                 | `ready-for-human`  | Requires human implementation            |
| `wontfix`                         | `wontfix`          | Will not be actioned                     |

When a skill mentions a triage state (e.g. "apply the `ready-for-agent` label"), use the corresponding label string from this table.

No action is needed unless you rename a label: edit the "Label in this repo" column, then run `gh label list` to confirm the names exist.
