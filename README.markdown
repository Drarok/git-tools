# Git Tools

## Introduction

This is a collection of scripts and aliases that I use regularly whilst working with [Git](https://git-scm.com/).

## Installation

1. Clone this repo somewhere e.g. `~/git-tools`
2. Source the [activate.sh](activate.sh) file in your shell init script e.g. `.zshrc` or `.bashrc`

For example, on my machines I run something like this:

```bash
git clone https://github.com/Drarok/git-tools.git ~/git-tools
echo 'source "$HOME/git-tools/activate.sh"' >> ~/.zshrc
```

## Aliases

By default, git-tools will set up some short aliases which you can see in [aliases-default.sh](aliases-default.sh). You can replace
these with your own by creating a file named `aliases.sh` in the `git-tools` directory. Note that `aliases.sh` will
take precedence over `aliases-default.sh` so be sure to copy over any aliases you want to keep.

| Alias | Command | Purpose |
| --- | --- | --- |
| `gb` | `git branch` | List or manage branches |
| `gfp` | `git fetch --prune` | Fetch updates and prune stale remote-tracking branches |
| `gsq [--cleanup]` | `_git_tools_squashed` | List or delete branches detected as squash-merged |
| `gmom [branch]` | `_git_tools_merge_origin` | Merge `origin/<branch>`, using the configured default if omitted |
| `gpfl` | `git push --force-with-lease` | Force-push with a lease check |
| `gpp` | `git pull --prune` | Pull updates and prune stale remote-tracking branches |
| `gr` | `_git_tools_cd_root` | Change to the repo's root directory |
| `grc` | `git rebase --continue` | Continue a rebase |
| `grm [branch]` | `_git_tools_git_rebase` | Interactively rebase onto `origin/<branch>`, using the configured default if omitted |
| `gs` | `git switch` | Switch branches |
| `gsp` | `git stash push` | Stash changes |
| `gst` | `git status` | Show working tree status |
| `gtdb` | `_git_tools_default_branch` | Get or manage the repo's default branch |
| `gwa` | `git worktree add` | Add a worktree |
| `gwl` | `git worktree list` | List worktrees |
| `gwp` | `git worktree prune` | Remove stale worktree metadata |
| `gwr` | `git worktree remove` | Remove a worktree |

## Functions

These are intended to be called from aliases, hence the long names.

A number of functions are registered by `activate.sh`:

- `_git_tools_cd_root`: change to the root directory of the current repo
- `_git_tools_default_branch`: wrapper for the default-branch tool, covered in the Tools section below
- `_git_tools_git_rebase`: shortcut for `git rebase -i origin/$default_branch`; optionally specify a branch to use instead of the configured default
- `_git_tools_merge_origin`: shortcut for `git merge origin/$default_branch`; optionally specify a branch to use instead of the configured default
- `_git_tools_root_dir`: outputs the root directory of the current repo
- `_git_tools_squashed`: lists (or deletes) local branches which have been squash-merged to the default branch

## Tools

### default-branch

Gets or sets the default branch for the current repo, so other git-tools functions know which branch to use. If you haven't set one, it defaults to `main`.

Call it as `gtdb [get]`, `gtdb set <branch>` or `gtdb rm`.
This isn't prefixed with `git-` because [default-branch.mjs](default-branch.mjs) is a Node.js module that needs the repo's path passed in. The `_git_tools_default_branch` function handles that, and its default alias is `gtdb`.

```bash
feature/new-buttons $ gtdb
main
```

You can set a different default for repos that use another branch:

```bash
feature/new-buttons $ gtdb set develop
Set default branch for ~/my-project to develop
feature/new-buttons $ gtdb get
develop
```

Settings are stored in `~/.config/git-tools/default-branch.json`, keyed by the repo's root directory. To remove a repo's setting and go back to `main`:

```bash
feature/new-buttons $ gtdb rm
Removed default branch for ~/my-project
```

### git-dead-branch

Lists (and optionally removes) branches that have been merged to "safe" branches – develop, main, and master by default.

Call it as `git dead-branch [options] [safe-branch ...]`.

Options:

- `--cleanup`, `-c`: delete the branches identified as dead
- `--force`, `-f`: use force deletion with `--cleanup`
- `--all`, `-a`: include remote branches when listing; cleanup is disabled with this option
- `--help`, `-h`: show usage

```bash
develop $ git dead-branch
feature/new-buttons
fix/something-cool
```

```bash
develop $ git dead-branch --cleanup
Deleted branch feature/new-buttons (was 2dd9a39).
Deleted branch fix/something-cool (was a3a5173).
```

If you are merging many features to a long-lived branch, you can specify that branch as "safe":

```bash
develop $ git dead-branch
There are no dead branches.
develop $ git dead-branch version-2 --cleanup
Deleted branch feature/v2-major-stuff (was 12abda1).
Deleted branch fix/v2-bug-fixes (was b347334).
```

It also supports checking (but not removing) remote branches.

```bash
develop $ git dead-branch -a
remotes/origin/feature/something-merged
```

### git-merged

If you are on a branch that has been merged upstream (such as when you still have your just-merged Pull Request branch checked out), you can use this to tidy up. Think of it as saying "The current branch has been merged to *&lt;branch&gt;*".
It switches to the destination branch (`develop` by default), does a `pull`, then deletes the branch you were on.
Finally, it also performs a prune on the remote, keeping the list of remote branches in sync with upstream.

Call it as `git merged [branch]`.

```bash
feature/new-buttons $ git merged
f628724..93a5b00  develop -> origin/develop
Deleted branch feature/new-buttons (was 2dd9a39).
develop $
```

You can specify the destination branch if needed:

```bash
hotfix/emergency-kittens $ git merged main
a5b8751..36c5316  main -> origin/main
Deleted branch hotfix/emergency-kittens (was 6adb76d).
main $
```

### git-profile

Simple management for different name/email combinations e.g. home and work.

Call it as `git profile` to list profiles, or `git profile <name>` to switch. Switching sets `user.name` and `user.email` in the current repo's Git config.
Profiles are stored in `~/.config/git-tools/git-profile.json` and can be reused across repos.

Options:

- `--add <name> --name <name> --email <email>`: save a new profile
- `--switch <name>`: switch to a saved profile, equivalent to `git profile <name>`
- `--import [name]`: save the current Git identity as a profile, named `default` if omitted
- `--rm <name>`: remove a saved profile without changing the repo's current identity
- `--help`: show usage

For example, create profiles for work and home:

```bash
develop $ git profile --add work --name 'Random Developer' --email 'r.developer@example.com'
develop $ git profile --add home --name 'G. R. R. Developer' --email 'grrd@example.org'
```

```bash
develop $ git profile home
Switched to profile home: G. R. R. Developer <grrd@example.org>
```

List profiles, with `*` marking the current identity:

```bash
develop $ git profile
  work (Random Developer <r.developer@example.com>)
* home (G. R. R. Developer <grrd@example.org>)
```

You can also import the current identity or remove a profile:

```bash
develop $ git profile --import current
develop $ git profile --rm current
```

### git-publish

This one is extremely lazy. When you have a new branch you want to push, you have to specify its name, and set a flag if you want to track it. No longer! This tool is a lazy person's `git push -u $remote $current_branch`.

Call it as `git publish [remote]`; the remote defaults to `origin`.

```bash
feature/brand-new-awesome $ git publish
Publishing feature/brand-new-awesome to origin.
Branch feature/brand-new-awesome set up to track remote branch feature/brand-new-awesome from origin.
```

You can optionally specify the name of your remote, like so:

```bash
feature/optional-remote-name $ git publish github
Publishing feature/optional-remote-name to github.
Branch feature/optional-remote-name set up to track remote branch feature/optional-remote-name from github.
```

### gsq

Lists local branches whose combined changes match a patch already in `origin/<default-branch>`, helping you tidy up after squash merges. Call it as `gsq [--cleanup]` through the `_git_tools_squashed` function.

It fetches and prunes `origin` before checking against the default branch configured with `gtdb`. It skips `main`, `master`, `develop` and `release/*`, as well as branches already merged by ancestry.

Options:

- `--cleanup`, `-C`: force-delete matching branches using `git branch -D`

Without the cleanup option, it only lists matches. For example, after the fetch output:

```bash
main $ gsq
feature/new-buttons
fix/something-cool
```

To delete matching branches:

```bash
main $ gsq --cleanup
Deleted branch feature/new-buttons (was 2dd9a39).
Deleted branch fix/something-cool (was a3a5173).
```

Detection uses patch equivalence. Squash merges whose changes were altered, such as during conflict resolution, may not be detected. Review the listed branches before using cleanup.
