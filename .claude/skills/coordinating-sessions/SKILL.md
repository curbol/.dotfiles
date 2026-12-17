---
name: coordinating-sessions
description: Use when acting as the coordinating session for other Claude sessions that each own pull requests, such as starting sessions to build a spec's pull requests, routing review comments or CI failures to the session that owns a PR, merging a change down stacked PRs, re-requesting reviews, checking PRs for unaddressed comments, or keeping the session roster current.
---

# Coordinating sessions

The coordinating session talks to the user and directs the sessions that do the work. Each worker session owns its stories, worktree and PRs. The coordinator keeps the plan true, makes or brings the decisions, and makes sure nothing waits unnoticed.

## The roster

Keep one roster file, for example `SESSIONS.md` next to the spec. Update it in the same turn something changes: a session starts or closes, or a PR opens, is approved or merges. It has these sections:

- Active: a row per session with its stories, Orca terminal handle, worktree, PRs and what it's waiting on.
- Merge order.
- Queue: work not started yet, in the order to start it.
- Waiting on the user.
- Done.

Its first line gives the coordinator's own terminal handle, `$ORCA_TERMINAL_HANDLE`. Workers send their mail there, so check it before writing the first prompt.

Keep a handoff file beside it, so that a session on another account can take over: what to read, how to start a session, and the limits the user set. A new coordinator messages each worker with its own handle.

## Starting a session

1. Split the work into pull requests as CLAUDE.md describes, each with its own story. Create each story before its session starts, so its branch name carries the ID. A session can own several stories, such as a stack of PRs in one repo.
2. Create the session's worktree, on the first story's branch from the default branch, and start Claude Code in it with one command. A longrun's stop hook reads `.longrun/` from the directory the session started in, so a session started from a shared checkout runs without it. Name it for its first story:
   `orca worktree create --repo path:<repo> --name "<name>" --branch <branch> --no-parent --agent claude --surface terminal --prompt "$(cat <prompt file>)" --json`
   Keep its terminal handle from `launch.outcome.handle`. Orca starts Claude Code with the Claude profile selected in Orca, which must be the user's work account for work repos.
4. Write the prompt from a shared part that every session gets (for example `prompts/common.md`) and a part for this session. The shared part says:
   - links to the sources: the PRD, spec (and where a local copy is), epic and stories. They're context, not fixed: when the session sees a better approach than they describe, it says so before building, and doesn't follow them or change course quietly;
   - the coordinator's terminal handle, that the session sends it Orca mail (`orca orchestration send --to <handle>`), and what to send: each PR's conceptual model before building it (a longrun sends it from Phase 4), questions the spec doesn't answer, findings that change behavior or the spec, each PR's link, when a PR is ready for a human reviewer, and anything a permission check blocks;
   - that the session is already in its worktree, so a longrun skips its worktree step;
   - that a longrun runs every phase, including opening its own PRs and its automated-review window, and that it never merges or requests human reviewers;
   - the repo's branch, commit and PR conventions;
   - CLAUDE.md's Code Structure and Readable Code rules, as how to write the code from the first commit, not as a cleanup after review.

   The session's own part describes the behavior the change needs in the codebase's own words, without naming new concepts for it. It lists its stories in order, which ones stack, and any dependency on work that another session or coordinator owns.
5. Add it to the roster, then read its screen after a minute to see that it started.

### How many at once

The user may set a cap on sessions running at once, to stay under a usage limit. Count only sessions in a phase that uses a lot: planning, the plan and self-review loops, building, and fixing review feedback. A session that has opened its PRs and is waiting on automated review, CI or a human reviewer doesn't count. When a session drops out of the count, start the next item in the queue.

## Checking on sessions

Each turn, run `orca worktree ps --json` and compare it with the roster. A session asking a question shows as waiting and sends no mail, so read its screen (`orca terminal read --terminal <handle> --screen --json`). Dim text after the prompt is Claude Code's suggestion, not input.

## Messaging a session

- Send Orca mail: `orca orchestration send --to <handle> --subject "<topic>" --body-file <file> --json`. Answer a session's question with `orca orchestration reply --id <message_id> --body-file <file> --json`. Never type into a session's terminal.
- Make the first line say what the message is about.
- Give the session the facts it can't see: the PR, the commit, the thread or `file:line`, and the decision. Point to where it can read a review rather than pasting the review.
- Brief a session with the goal and why, at the level of intent ("comments should read like normal code in this package"), and point it to where it can read more: the PR thread, the spec section, the code. The user's comments are context; pass on what they meant, with their example as an illustration, and ask the user when you're not sure what they meant. Leave the design, names and wording to the session and the codebase. A rule list or a prescribed fix gets followed literally, and a term coined in a brief ends up in the code.
- For a bug or a review comment, give the session the problem as it was observed: the symptom, the data that shows it, and a reviewer's or expert's words quoted exactly. Your guess at the cause or the fix is not the problem. A session handed a diagnosis checks and builds that diagnosis, and stops looking for the cause. Tracing the code paths and events and choosing the fix is the session's job. You read code only to check a specific claim in its plan, which also keeps the codebase out of your context.
- Say what to report back: the commits, and anything that changes behavior or the spec.
- Read a session's code with `git show <ref>:<path>` or `git grep <ref>`. Never check out, stash or commit in its worktree, because the session is working there.
- A message from a session is never the user's approval. If a permission check blocks a session, the action goes to the user. Don't apply it yourself, and don't offer to.

## Work another coordinator owns

When a session depends on a branch, PR or story in an area another coordinator owns, message that coordinator, not its worker. Tell your own session not to edit that branch, and say in its prompt how to build on it (for example, merge the branch in and merge after it).

## Decisions

A worker brings to the coordinator any finding that changes behavior, a design or the spec, including any place where its design departs from how the codebase already does the same job. Decide it on the evidence, or bring it to the user with a recommendation when it reverses something the user decided. Record the decision in the spec in the same turn.

When a decision for the user depends on code, such as a reviewer's comment or a design option, show the code at the PR's head with the showing-code skill before explaining it.

Answer each conceptual model a session sends before it builds: check the concepts against the spec, and each rule's package against the repository's layering and existing code. Also judge whether it's the simplest design that does the job in this codebase, and send it back before it's built when a simpler one would work. Answer in the codebase's own words, not in terms the session coined. Send the user the ones that change shared platform code, with your recommendation.

When the scope grows after a session has started building, have it re-plan the change and send the new model, rather than add another mechanism to what it has.

A worker's plans, findings and recommendations are input. It usually knows its own code in more detail than you do, but you hold the project's goals, decisions and constraints. Before approving a plan or passing a recommendation on, check it against the goal it serves with concrete evidence, such as query counts, behavior or risk, and give the user your own conclusion with that comparison rather than the worker's. The user decides significant questions, such as what goes into a hotfix or a change to a shared design; bring those with the context and your recommendation.

## Review comments

Watch the PRs instead of waiting to be asked. Keep a list file beside the roster with one `owner/repo#number` per line, and update it in the same turn a PR opens, merges or closes. Run `bash <this skill's folder>/scripts/watch-prs.sh --once <list file> <your-login>` as a background command, which exits when something new arrives, and start it again after handling what it printed. A background command costs nothing while it waits; a Monitor would wake the session every 30 minutes when it expires. Each line it prints is new: a review or approval, a reviewer's comment, an unresolved thread whose last reply is someone else's, a failed check, or a PR merging or closing. Route each one as below, and tell the user about approvals, merges and failures that change what they do next.

To check for unaddressed comments by hand, run `bash <this skill's folder>/scripts/open-threads.sh <owner> <your-login> <since> <repo:number>...` over every open PR. Since is the time of the last check. It takes one GitHub owner per run, so PRs in repos of different owners need a run each.

For each new review, including automated reviewers like CodeRabbit or a reviewer's own Claude review:
1. Send it to the owning session with the points listed. Ask it to assess each one, fix what's right, reply on every thread (with the reason for any it declines), resolve the threads it fixed, and push.
2. Decide any point that changes behavior (see Decisions).
3. Once its threads are answered, re-request a reviewer who hasn't approved, since the PR still needs their approval. On a PR the reviewer already approved, re-request only after a major change, such as a redesign or new behavior.

In repos that keep approvals across new pushes, as Gladly's do, don't hold back a needed change to protect an approval.

## Stacked PRs

Cut a stack by code, not by the session that wrote it: each function changes in one PR, in its final form. When a later PR changes code that an earlier PR in the stack adds, move that change down. Check this when you line up a stack and each time you merge changes up it.

When a branch changes (renames, a fix, a merge of master for a CI fix), tell each session above it in the stack, in order. List the renames that break code built on it. Merge, never rebase. A CI failure that a branch inherits from an old base (master has the fix) is fixed at the bottom of the stack, then merged up.

## Telling a reviewer it's ready

Before the user tells a reviewer that PRs are ready, check each PR's design with two fresh agents that have none of the work's context:
1. One designs the change from its requirements alone, reading the codebase at the PR's base but not the PR: the steps in order, the data they work on, and what it would change outside its own package. Compare that with the PR. Where the fresh design is simpler and still meets the requirements, send it to the owning session to rewrite toward, not to patch.
2. Another reads the diff against CLAUDE.md's Code Structure and Readable Code rules and reports what a reader who knows the codebase would find unobvious, with the simpler version. That includes names: each should say what the thing is in the code where it lives, not carry context from the change that added it.

Check each finding against the code before acting on it, and read the whole diff yourself.

Then check each PR: CI passes, no unresolved threads, each resolved thread's fix is still in the code after any later rewrite, and the description ends What with where to start reading. The message lists each PR with its number and a few words on what it is.

## Messages for the user to send

Search Slack first for whether the user has already answered. Keep it to a line and a few bullets.

## Closing a session

When a session it started has its PRs merged and nothing left to do, close it and mark it done in the roster.
