---
name: pr-walkthrough
description: Use when the user wants to be walked through a pull request's code, or a stack of PRs, to understand what it does and how its code paths connect, with the code shown in a Neovim pane beside the chat.
---

# Walking through a PR

The user didn't write the code and may not know these parts of the codebase. Show each piece of code in a read-only Neovim pane beside the chat and explain it in the chat, one stop at a time, so they never have to hunt through calls themselves. This is read-only: change no code and post nothing.

The showing-code skill covers the worktree, the pane and how to drive it. Follow it for those parts.

## Setup

1. Make the worktree at the PR's head (`origin/<head branch>`). The PR's own changes are `git diff <merge-base>...HEAD`, where the merge base is `git merge-base origin/<base branch> HEAD`. Use the merge base, not the base branch's tip, which can show changes the PR doesn't make.
2. Read the PR description (`env -u GITHUB_TOKEN gh pr view <pr>`), the diff, and enough code around it to plan the stops. Start from the description's "Where to start reading" if it has one, then follow the calls a reader would follow: the route, the top-level action, then each helper in call order. Show the plan as a short numbered list before the first stop.
3. Open the pane on the first file, with gitsigns colored against the merge base.

## Each stop

- Say which file and function you're showing, and what the code does and why, in a few plain sentences: the problem each piece solves, not a line-by-line reading. Then wait for "go on" or a question.
- When the code calls something that matters, show the callee, then come back.
- Answer questions from the code you've read, and compare with the default branch when the question is what changed. A small concrete example (v4.2 versus v4.3) often helps.
- If you said something wrong, correct it at the start of the next stop.
- If the user asks you to pass feedback to the PR's owner or a coordinating session, send it.

## When the PR changes

PRs often change during a walkthrough. When the user asks to refresh, fetch, move the worktree to `origin/<head branch>`, reload the pane, and put the view back where you were.

## A stack of PRs

Walk the PRs in merge order, each against its own base. Use a new worktree and a new merge base for each, and reuse the same pane.

## At the end

Offer a short summary. When the user says they're done, close the pane and remove the worktree.
