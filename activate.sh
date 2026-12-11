if [ -n "$BASH_VERSION" ]; then
  ROOT_DIR=$(dirname $BASH_SOURCE)
elif [ -n "$ZSH_VERSION" ]; then
  ROOT_DIR=$(dirname "${(%):-%x}")
fi

if [[ "$PATH" == *"$ROOT_DIR"* ]]; then
  echo "[WARN] Path already includes git-tools, skipped"
else
  export PATH="$PATH:$ROOT_DIR"
fi

function _git_tools_root_dir {
  git rev-parse --show-toplevel
}

# Quick cd to root of git repo.
function _git_tools_cd_root {
  GIT_ROOT=$(_git_tools_root_dir)

  if [ "$GIT_ROOT" = "" ]; then
    return 128
  fi

  cd "$GIT_ROOT"
}

function _git_tools_default_branch {
  GIT_ROOT=$(_git_tools_root_dir)

  if [ "$GIT_ROOT" = "" ]; then
    return 128
  fi

  node "$ROOT_DIR/default-branch.mjs" "$GIT_ROOT" "$@"
}

function _git_tools_git_rebase {
  git rebase -i "origin/${1:-$(_git_tools_default_branch)}"
}

function _git_tools_merge_origin {
  git merge "origin/${1:-$(_git_tools_default_branch)}"
}

function _git_tools_squashed {
  case "${1:-}" in
    --cleanup|-C) cleanup=true ;;
    *) cleanup=false ;;
  esac

  function squashed {
    if "$cleanup"; then
      git branch -D "$1"
    else
      echo "$1"
    fi
  }

  git fetch --prune origin

  main_branch=$(_git_tools_default_branch)
  target=origin/$main_branch

  git for-each-ref --format='%(refname:short)' refs/heads/ | while IFS= read -r branch; do
    case "$branch" in
      main|master|develop|release/*) continue ;;
    esac

    base=$(git merge-base "$target" "$branch") || continue

    if git merge-base --is-ancestor "$branch" "$target"; then
      continue
    fi

    squash=$(git commit-tree "$branch^{tree}" \
      -p "$base" -m "Temporary squash check") || continue

    case "$(git cherry "$target" "$squash")" in
      "- "*) squashed "$branch" ;;
    esac
  done
}

# These are internal functions and should not be used directly, hence the double-underscore prefix.

function __git_tools_alias_path {
  CANDIDATES=("aliases.sh" "aliases-default.sh")
  for CANDIDATE_NAME in ${CANDIDATES[@]}; do
    CANDIDATE_PATH="$ROOT_DIR/$CANDIDATE_NAME"
    if [ -f "$CANDIDATE_PATH" ]; then
      echo $CANDIDATE_PATH
      return
    fi
  done
}

function __git_tools_load {
  ALIAS_PATH=$(__git_tools_alias_path)
  if [ ! -z "$ALIAS_PATH" ]; then
    source "$ALIAS_PATH"
  fi
}

__git_tools_load
