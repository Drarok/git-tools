# Git Tools

## Introduction

This is a collection of scripts and aliases that I use regularly whilst working with [Git](https://git-scm.com/).

## Installation

1. Clone this repo somewhere e.g. `~/git-tools`
2. Source the `activate.sh` file in your shell init script e.g. `.zshrc` or `.bashrc`

For example, on my machines I run something like this:

```bash
git clone https://github.com/Drarok/git-tools.git ~/git-tools
echo 'source "$HOME/git-tools/activate.sh"' >> ~/.zshrc
```

## Aliases

By default, git-tools will set up some short aliases which you can see in `aliases-default.sh`. You can replace
these with your own by creating a file named `aliases.sh` in the `git-tools` directory. Note that `aliases.sh` will
take precedence over `aliases-default.sh` so be sure to copy over any aliases you want to keep.

## Functions

These are intended to be called from aliases, hence the long names.

A number of functions are registered by `activate.sh`:

- `_git_tools_cd_root`: change to the root directory of the current repo
- `_git_tools_default_branch`: wrapper for the default-branch tool, covered in the Tools section below
- `_git_tools_git_rebase`: shortcut for `git rebase -i origin/$default_branch`; optionally specify a branch to use instead of the configured default
- `_git_tools_merge_origin`: shortcut for `git merge origin/$default_branch`; optionally specify a branch to use instead of the configured default
- `_git_tools_root_dir`: outputs the root directory of the current repo
- `_git_tools_squashed`: lists (or deletes) local branches which have been squash-merged to the default branch

## The Tools

### default-branch

This isn't prefixed with `git-` because it's a Node.js module and needs some parameters passed in. You should call its function `_git_tools_default_branch` from an alias, the default is `gtdb`.

Gets or sets the default branch for the current repo, so other git-tools functions know which branch to use. If you haven't set one, it defaults to `main`.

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

Options:
- `--cleanup`, `-C`: Deletes the branches identified as dead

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

If you are on a branch that has been merged upstream (such as when you still have your just-merged Pull Request branch checked out), you can use this to tidy up. Think of is as saying "The current branch has been merged to *&lt;branch&gt;*".
It switches to the destination branch (`develop` by default), does a `pull`, then deletes the branch you were on.
Finally, it also performs a prune on the remote, keeping the list of remote branches in sync with upstream.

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

```bash
develop $ git profile --add work --name 'Random Developer' --email 'r.developer@example.com'
develop $ git profile --add home --name 'G. R. R. Developer' --email 'grrd@example.org'
```

```bash
develop $ git profile home
Switched to profile home: G. R. R. Developer <grrd@example.org>
```

```bash
develop $ git profile
  work (Random Developer <r.developer@example.com>)
* home (G. R. R. Developer <grrd@example.org>)
```

### git-publish

This one is extremely lazy. When you have a new branch you want to push, you have to specify its name, and set a flag if you want to track it. No longer! This tool is a lazy person's `git push -u $remote $current_branch`.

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
