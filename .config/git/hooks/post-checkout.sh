#!/usr/bin/env bash

# MIT Copyright (C) 2026 Nikolas Schröter. All rights reserved.
#
# Permission is hereby granted, free of charge, to any person obtaining a copy of this software
# and associated documentation files (the “Software”), to deal in the Software without
# restriction, including without limitation the rights to use, copy, modify, merge, publish,
# distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
# Software is furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all copies or
# substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
# THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR
# OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
# ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
# OTHER DEALINGS IN THE SOFTWARE.


set -e

###
# Clones the dependencies of the worktree that `git worktree add` ran in into the new worktree.
# git runs this hook as a child of that command, so the folder of the parent process is the source.
# Other repositories and worktrees without dependencies fall back to the worktree of the default branch.
#
# @since 1.1.0
# @category Utils
##
__post_checkout() {
  local src
  local common="$( git rev-parse --path-format=absolute --git-common-dir )"
  local head="$( git --git-dir "$common" symbolic-ref HEAD )"
  local fallback="$( git worktree list --porcelain | awk -v head="$head" '/^worktree / { dir = substr($0, 10) } $0 == "branch " head { print dir }' )"

  if [ "$( uname )" = "Darwin" ]; then
    src="$( lsof -a -p "$PPID" -d cwd -Fn | sed -n 's/^n//p' )"
  else
    src="$( readlink "/proc/$PPID/cwd" )"
  fi

  if [ "$( git -C "$src" rev-parse --path-format=absolute --git-common-dir 2> /dev/null )" != "$common" ]; then
    src="$fallback"
  elif [ ! -d "$src/node_modules" ]; then
    src="$fallback"
  fi

  if [ -d "$src/node_modules" ] && [ "$( uname )" = "Darwin" ]; then
    cp -Rc "$src/node_modules" node_modules
  elif [ -d "$src/node_modules" ]; then
    cp -R --reflink=auto "$src/node_modules" node_modules
  fi

  if [ -f "$src/.yarn/install-state.gz" ] && [ -d .yarn ]; then
    cp "$src/.yarn/install-state.gz" .yarn/install-state.gz
  fi
}

if [[ "$1" =~ ^0+$ ]] && [ ! -e node_modules ]; then
  __post_checkout
fi
