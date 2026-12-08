---
name: showing-code
description: Use when a discussion with the user turns to specific code, such as a review comment, a design choice, a name, or how a function works, so they can read the code itself next to the explanation.
---

# Showing code

A summary of code loses the detail the user needs to judge it, and hides wording that only reads oddly in the code itself. When the discussion is about specific code, show it in a read-only Neovim pane beside the chat and explain it in the chat. A few lines can go in a code block in the chat instead.

## Opening the pane

1. Use a detached worktree at the commit being discussed, so nobody's working copy is involved. Never check out branches in the user's checkout or in another session's worktree.
   `git -C <repo> fetch -q origin && git -C <repo> worktree add --detach ~/code/worktrees/walkthrough-<pr> <ref>`
   If that worktree already exists, move it with `git -C <worktree> checkout --detach <ref>`.
2. Find the chat's Rex session and block in `$REX_SESSION` and `$REX_BLOCK`. When they're empty, list the session's blocks (`rex block list -s <session> --json`) and `rex capture` each one to find the block showing this chat.
3. Open your own Neovim beside the chat, in the same tab:
   `rex split -s <session> -b <block> --split=right --ratio 60 --label Code --focus=false -c <worktree> --json -- nvim -R --listen <scratchpad>/code.sock <file>`
   You own it, so `:only`, splits and `:qa!` are safe in it.
4. If the user's config has gitsigns, color what changed: `:Gitsigns change_base <base> true` and `:Gitsigns toggle_linehl true`. The base is the merge base for a whole PR, or the commit before the change being discussed. Run `change_base` again in each window after opening a file there.

## Driving Neovim

Send keys with `nvim --server <sock> --remote-send '<keys>'`, starting with `<C-\><C-N>`, and read state with `--remote-expr`.
- Open a file with `:e <path>`, jump with `:<line>`, and center with `zz` on a line in the middle of the code you're showing. The user's `scrolloff` can push `zt` far off, so check the view with `line('w0', win)` and `line('w$', win)`.
- Mark the lines you're talking about with `:call matchaddpos('Underlined', [lines])`, which stays readable over diff colors. Matches belong to a window, so run `:call clearmatches()` in each window before moving on.
- To show a caller and a callee together, use `:rightbelow vsplit <file>`: the caller stays on the left. For a third function, use `:rightbelow split`.
- To show before and after, write `git show <old ref>:<path>` to a scratch file whose name ends in the file's extension (`old-<sha>-<name>.go`), so it gets syntax colors, and open it with `:leftabove vsplit`: old on the left, new on the right.
- After moving the worktree to a new commit, reload each window with `:e!` and find the line numbers again (`grep -n`). After the user changes their Neovim config, restart the pane.
- When listing windows, skip floating ones (`nvim_win_get_config(w).relative != ''`), which plugins like scrollview and noice create. A new pane reports 24x80 until it's drawn.

## Explaining

- Say which file and function each window shows, and give line numbers in the chat (for example "**1362:** ...") that match the lines you underlined.
- Say what the code does and why in plain words. When the user has to ask what a name or phrase means, it's often unclear in the code too: say so and recommend a clearer one.
- For code you haven't opened, say "I haven't read X" instead of describing it.

## Closing

Close the pane when that discussion is over: the user made the decision, or the topic moved on. Run `:qa!` through the socket and remove the socket file; "connection refused" from a pane that already closed is harmless. Remove the worktree with `git -C <repo> worktree remove <worktree>` once no more code from that PR is likely to come up.
