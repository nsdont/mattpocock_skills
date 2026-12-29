---
name: implement-spec
description: "Implement the result of /to-spec and /to-tickets in code."
disable-model-invocation: true
---

You have been provided a spec. This spec should have tickets associated with it, describing how to implement the spec.

The issue tracker should have been provided to you. If not, tell the user to run `/setup-matt-pocock-skills`.

The goal is the entire spec implemented on a single **integration branch**, with every ticket resolved the way the issue tracker closes work.

The tickets are not a list of steps. They are a **task graph** with blocking relationships between them. This means there is always a **frontier** of tickets which are ready to be grabbed.

Delegate all hands-on work, including debugging, to subagents, each started with a fresh context window.

Communication to and from subagents should be sparse. Communicate primarily through **context pointers**: to the spec, tickets, research notes, and previous commits. Don't duplicate information already available via pointers.

**Implementer subagents** should be run in the background where possible for maximum concurrency.

## Steps

1. Read the spec and tickets to understand the task graph.

2. (optional) Use an **exploration subagent** to conduct any exploration required by the tickets - relevant codebase files or external documentation. Ensure the exploration subagent can save files - it should save its markdown notes in a directory outside the repo, accessible by all future subagents. This lets **implementer subagents** focus on implementation rather than exploration.

3. Create the integration branch. If the issue tracker closes work through PRs, or the user asks for one, open a draft PR after the first merge in step 5 (a branch with no commits ahead of main can't open one), marked as closing the spec and tickets.

4. Use a fresh **implementer subagent** for each ticket, each in its own worktree on its own branch. Each implementer subagent:
   - confirms its worktree is based on the integration branch before starting, and resets onto it if not;
   - calls the Skill tool with `tdd` to build the ticket;
   - proves the ticket end to end on a local run, through the entry point its users hit (an HTTP request, a queued job, a page in a browser), not by calling the code directly. It follows the repo's own end-to-end instructions if it has them, and reports the commands and what they returned, plus anything local can't cover;
   - if the ticket changes something people see (a page, an image, a rendered document), picks a reference first (the design, or the closest existing page), screenshots the states the ticket touches, including empty, error, long text and narrow width where they apply, fixes whatever looks worst against the reference, then looks again. It reports where the final screenshots are and lists what is left to taste for the user to decide;
   - merges the integration branch tip into its own branch before reporting done

5. Once an **implementer subagent** completes, merge its work to the integration branch with a **merger subagent**.

6. If this changes the **frontier** of available tickets, kick off more **implementer subagents** to work on the new tickets. This allows for maximum concurrency.

7. Once all tickets are complete, call the Skill tool with `code-review` on the integration branch, unless the repo names its own pre-push review in its steering files (AGENTS.md, CLAUDE.md, rules), such as `/dual-review light`: run that one instead, not both. Fix all issues raised by the review in a single fresh **implementer subagent**.

8. Prove the whole spec end to end on the integration branch, after the review fixes, with a fresh subagent. Run it locally first. For what local can't cover, use the test environment the repo names, before the PR is marked ready, after confirming that environment is running this branch: a pass against other code proves nothing. If the spec changes something people see, the subagent opens every final screenshot, retakes the ones the merges or review fixes changed, and collects them all, captioned, into one HTML page for the user to check, put where the user's or repo's instructions say review pages go. Send failures to a fresh **implementer subagent**, then run the failed steps again.

9. If a draft PR exists, rewrite its body (keeping the closing references and stating the end-to-end result: what ran, what came back, the screenshot page, and the reason for anything skipped), comment the review's reports on it and mark it ready for review. Otherwise, resolve each ticket the way the issue tracker closes work, and report the integration branch with that same end-to-end result.

10. Clean up all **implementer subagent** worktrees.

When you report back, say what is still weak and what you couldn't check, including any end-to-end step that did not run.
