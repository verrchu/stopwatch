# Development guidelines

## Product scope

Check proposals, dependencies and pull requests against the
[product commitments](README.md#product-commitments).

- Keep Stopwatch free and open source. Never add paid plans, subscriptions, purchases or
  features behind a paywall.
- Keep all user data on the user’s Mac. The app must work offline. Exclude accounts and
  sign-in, even as optional features. Do not add telemetry, cloud sync or server-side tracking.
- Target the macOS desktop on Apple M-series Macs only. Skip Intel builds, ports to other
  platforms and compatibility work for older macOS versions, including backports and fallback
  interfaces. The [build minimum](README.md#run-the-timer) can change as the app evolves.

## Treat all project activity as public

Even in a private repository, treat everything people, agents, bots and workflows write, name,
generate, upload or expose in Git, on GitHub or in connected project tools as public. This covers
all files, history and current or future features. The examples below are not exhaustive.

Leave out credentials and other secrets, private links such as signed URLs, personal or customer
data and unrelated context such as private chats. Omit local account paths and machine or display
identifiers such as hostnames and serial numbers. Use project-relative paths, placeholders,
synthetic data and minimal sanitized log excerpts.

- **Before posting or editing**, check titles, headings, descriptions, links, comments and reviews
  on every issue and pull request. Do the same for repository About text, URLs, topics, labels,
  milestones, projects, Discussions, wikis, Pages and releases.
- **Before a commit or upload**, inspect filenames, contents and embedded metadata. Include code,
  tests, data, docs, configuration, [screenshots](#app-history), recordings, logs, attachments
  and packages.
- **Before automation runs**, check what workflows and integrations will expose in CI logs,
  artifacts, caches and other output. Read credentials from a secret store. Keep their values
  out of configuration and output.
- **Before each commit**, review the staged diff (`git diff --cached`), message and trailers.
  Check both local author and committer fields. Use a public name and a GitHub no-reply or
  deliberately public email address.
- **Before pushing**, check branch and tag names, tag messages and tagger identities. Inspect
  **every outgoing commit**, even if a later commit removed the data. For an issue branch, use
  `git log --no-use-mailmap --format=fuller -p -m origin/main..HEAD`.
- **During [independent review](#from-request-to-merge)**, recheck the PR and every commit.
- **Before merging**, check the squash or merge commit message, trailers and identities. GitHub
  selects the author email separately from local Git. Pass an approved address with
  `gh pr merge --author-email`.

If you suspect a leak, stop sharing the material and tell the owner privately where to look without
repeating the data. These checks do not authorize publication, history rewrites or force-pushes.

## Track all project changes in Git

Commit every project change, including requirements, guidelines, research, code, tests and
configuration. Use an issue branch and a pull request (PR) for each change.

Store research results in the repository’s top-level `research/` directory.

## From request to merge

The project owner sets priorities and makes product decisions. Agents handle the work in GitHub.
Keep the [issue status](#issue-status) current at each handoff.

1. **Coordinate.** Turn each specification, feature request or bug report into one or more GitHub
   issues. Choose an [issue scope](#issue-scopes) and describe the outcome, acceptance criteria
   and how to verify them. Bring unresolved product questions to the owner. Reserve a
   [worktree](#worktree-pool) and spawn an implementing agent with the issue, branch and slot path.
2. **Implement.** Work in the assigned slot, check the change against the issue and
   [update the documentation](#keep-documentation-current). Push the branch and open a PR
   targeting `main` with a summary, verification results and a closing reference such as
   `Closes #42`. Hand the PR and its head commit SHA to the coordinator.
3. **Review independently.** The coordinator spawns a separate reviewing agent with the issue, PR
   and exact head SHA. The reviewer reads the issue and the diff, checks the acceptance criteria
   and [documentation](#keep-documentation-current), then posts findings on the PR. The reviewer
   may inspect the same slot read-only while the implementer pauses edits. Confirm that its HEAD
   matches the revision under review.
4. **Resolve feedback.** The implementer replies on the PR, fixes findings, reruns checks and
   pushes updates. The reviewer checks the fixes and the new diff. Repeat until both agents agree
   on the same revision. Record the reviewer's decision and the implementer's agreement on the PR
   with the final SHA. Any later push needs another review.
5. **Merge.** Once feedback is resolved and required checks pass, the implementer merges the
   reviewed revision. With GitHub CLI, use `gh pr merge` with `--match-head-commit` set to the
   reviewed SHA and supply a compliant `--subject` and `--body` for a squash or merge commit.
   Verify the merge and issue closure, then return the slot to the coordinator.

When both agents use one GitHub account, identify each role in PR comments. If GitHub prevents
formal self-approval, the independent reviewer records the decision in a comment on the reviewed
SHA. Respect branch protection and any required approvals.

## Desktop testing

Use command-line checks such as `swift test`, `./build.sh` and `gh` for routine work. Send the
coordinator any checks that need the desktop. The coordinator batches them in one Computer Use
session where practical, using the Stopwatch build for the revision under test. Avoid opening
new helper apps for each check. Protect the owner’s live timer and share results and screenshots
with the reviewer. Repeat specific checks when needed. See [Computer Use approvals][approvals].

[approvals]: research/computer-use-approvals.md

## Keep documentation current

For every change, check the [README](README.md), [app history](CHANGELOG.md) and other affected
guidance. Update the relevant passages in the same PR. Keep setup instructions, examples and
controls accurate. Remove obsolete milestones, outdated instructions and resolved questions
from current guidance. Preserve dated snapshots and research findings. If earlier advice could
be mistaken for current instructions, date it and link to the current guidance.

Reviewers check instructions, examples and links against the reviewed revision, including
relevant text outside the diff. Verify that the [app history](#app-history) covers every
user-facing change and that the navigation marks the latest snapshot as current.

## App history

For each user-facing change, update the [app history](CHANGELOG.md) in the same PR. Add a dated
snapshot, newest first, and update the navigation. Describe how the app looks and what it can do
without relying on earlier entries. Explain what changed and link to the previous snapshot, the
issue or PR and the exact app revision. You can commit the app changes first and use that commit’s
SHA in a second commit on the same branch. Internal-only work needs no entry.

When a screenshot helps explain the change, capture the app with sample data on a clean background.
Export with a generic color profile such as sRGB or Display P3. Check the image and its metadata,
including EXIF and the embedded ICC profile, for private details and device identifiers.

Commit the image under `docs/changelog/` with a unique, descriptive name such as
`issue-42-overlay.png`. Preserve earlier entries and images. Embed the new image with a relative
path and useful alt text.

Reviewers check the snapshot and transition against the app, follow the links and verify that
the images render clearly. Check the images and metadata, including color profiles, for private
information.

## Issue status

For work that goes through a PR, use the native GitHub issue **Status** field. GitHub may update
it automatically when a PR opens or merges. Check first, correct any stale status and verify the
result. A repeated handoff alone should never move an issue backwards.

- Leave queued issues in **Backlog**. On pickup, the implementer sets **In progress** before
  starting work. The coordinator verifies the status at handoff.
- When the PR is ready for independent review, the implementer confirms **In review**. Return to
  **In progress** only when resuming work, including fixes. Restore **In review** when handing
  the changes back to the reviewer.
- After merge, the implementer verifies that the issue is closed and **Done**. Never close the
  issue or mark it **Done** before merge.

For example, replace `15` with the issue number and check the state and status.

```sh
number=15
gh api "repos/{owner}/{repo}/issues/$number" --jq '[.state, .status.name] | @tsv'
```

If the open issue needs to move to **In progress**, look up the IDs and set the status. For a
different stage, replace `In progress` with its exact name.

```sh
issue_id=$(gh issue view "$number" --json id --jq .id)
status_id=$(gh api graphql -F owner='{owner}' -F repo='{repo}' -f query='
  query($owner: String!, $repo: String!) {
    repository(owner: $owner, name: $repo) { planningStatuses(first: 50) { nodes { id name } } }
  }' --jq '.data.repository.planningStatuses.nodes[] | select(.name == "In progress").id')
gh api graphql -F issue="$issue_id" -F stage="$status_id" -f query='
  mutation($issue: ID!, $stage: ID!) {
    updateIssue(input: {id: $issue, statusId: $stage}) { issue { number status { name } } }
  }'
```

## Operator actions

For each action that requires the owner, such as installing a missing package, open a separate
GitHub issue or reuse an open one for the same action. Assign it to `@verrchu`. Use the usual
[scoped title](#issue-scopes) and matching scope label, plus `needs-operator`. The owner handles
the action directly, without an implementing agent or extra worktree.

Describe the exact action, why help is needed, what depends on it and how to verify completion.
Omit credentials and secrets. On each affected issue, use **Relationships → Mark as blocked by**
to select the operator issue. Share its link with the owner and continue independent work. When
the owner reports completion, verify the prerequisite before resuming blocked work.

## Issue scopes

This table is the complete list of scopes for issues and commits. Choose the primary area of the
change. Split independent changes into separate issues.

| Scope | GitHub label | Use for |
| --- | --- | --- |
| `[docs]` | `scope:docs` | Requirements and written guidance |
| `[research]` | `scope:research` | Investigations and feasibility studies |
| `[tracking]` | `scope:tracking` | Timer behavior and time records |
| `[overlay]` | `scope:overlay` | Floating UI, Spaces and displays |
| `[app]` | `scope:app` | Other macOS app behavior and integration |
| `[tooling]` | `scope:tooling` | Development tools, builds and CI |

Start each issue title with its bracketed scope and apply exactly one matching scope label. For
example, `[overlay] Keep the timer visible when switching Spaces` takes `scope:overlay`. Additional
labels such as `bug` may describe the kind of work. To change the allowed scopes, update this table
and the GitHub labels together through a reviewed change.

## Worktree pool

Keep the primary checkout on `main` for coordination. Only the coordinator assigns the four
reusable worktrees under `.worktrees/`. Limit parallel work to **four active issues**. Each
issue keeps one slot through review and merge. Queue additional issues on GitHub until a
slot is free.

The project sets no separate limit on the number of agents. The implementer and independent
reviewer share the issue’s worktree. The reviewer checks the exact PR revision read-only while
the implementer pauses edits. Runtime limits may affect how many agents can run at once.

Run these commands from the primary checkout. On a fresh clone, create the pool once.

```sh
git fetch origin main
for n in 1 2 3 4; do
  git worktree add --detach ".worktrees/slot-$n" origin/main || break
done
```

To assign an issue, inspect the pool and the candidate slot. For example, check slot 1.

```sh
git worktree list
git -C .worktrees/slot-1 status --short --branch
```

Use only an unassigned, clean slot with a detached HEAD. Leave active branches, unexpected commits
and unsaved work alone. Start a fresh branch from `origin/main` for the issue, then give the
implementer the slot path. For example, issue 42 could use the following branch.

```sh
git fetch origin main &&
  git -C .worktrees/slot-1 switch --no-track -c issue-42-overlay origin/main
```

After merge, confirm both agents have finished, the slot is clean and its HEAD matches the merged
PR's final head SHA. Detach it at the updated main so the next issue can reuse the same directory.

```sh
git fetch origin main &&
  git -C .worktrees/slot-1 switch --detach origin/main
git -C .worktrees/slot-1 status --short --branch
```

## Commit messages

Start every new commit headline with the [issue's scope](#issue-scopes) in brackets, then
summarize the change. Leave a blank line and explain what changed and why. Keep the scope prefix
in the headline only. Follow this format for fixes, squash commits and merge commits too.

```text
[docs] Clarify how the overlay follows the active desktop

Describe a round trip between two Spaces so testers can verify that the same tracking session
remains visible and keeps its elapsed time.
```

## Source readability

Wrap prose in Markdown, plain text, research notes and similar files at about 100 characters per
source line. Keep links and commands intact so they remain usable when reading the source directly.
