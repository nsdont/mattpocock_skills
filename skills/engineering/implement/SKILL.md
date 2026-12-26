---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it (and its spec, if any) from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Call the Skill tool with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Then prove the change end to end, through the entry point its users hit (an HTTP request, a queued job, a page in a browser), not by calling the code directly. Follow the repo's own end-to-end instructions if it has them. Run it locally first. If local can't cover it, say what is missing and use the test environment the repo names, after confirming that environment is running this change: a pass against older deployed code proves nothing.

If the work changes something people see (a page, an image, a rendered document), look at it before committing. Pick a reference first: the design, or the closest existing page. Screenshot the states the ticket touches, including empty, error, long text and narrow width where they apply. Compare them with the reference, fix whatever looks worst, then look again. Stop when only matters of taste are left, and list those for the user instead of deciding them. Collect every final screenshot, captioned, into one HTML page for the user to check, and put it where the user's or repo's instructions say review pages go.

Once done, commit your work to the current branch.

Then call the Skill tool with "code-review" to review all commits made in this session, unless the repo names its own pre-push review in its steering files (AGENTS.md, CLAUDE.md, rules), such as `/dual-review light`: run that one instead, not both. Commit any fixes on top.

When you report back, say what is still weak and what you couldn't check, including any end-to-end step that did not run.
