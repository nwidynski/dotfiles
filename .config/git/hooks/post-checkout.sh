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
# Clones node_modules into a new worktree from the folder of the parent git command,
# or from the worktree of the default branch when that folder has none.
#
# @since 1.1.0
# @category Utils
##
__post_checkout() {
  local head="$( git -C "$( git rev-parse --git-common-dir )" symbolic-ref HEAD )"

  if [ ! -d "$1/node_modules" ]; then
    set -- "$( git worktree list --porcelain | awk -v head="$head" '
      $1 == "worktree" { dir = substr($0, 10) }
      $1 == "branch" && $2 == head { print dir }
    ' )"
  fi

  if [ -d "$1/node_modules" ] && [ "$( uname )" = "Darwin" ]; then
    cp -Rc "$1/node_modules" node_modules
  elif [ -d "$1/node_modules" ]; then
    cp -R --reflink=auto "$1/node_modules" node_modules
  fi

  if [ -f "$1/.yarn/install-state.gz" ] && [ -d .yarn ]; then
    cp "$1/.yarn/install-state.gz" .yarn/install-state.gz
  fi
}

if [[ "$1" =~ ^0+$ ]] && [ -f .git ] && [ ! -e node_modules ]; then
  __post_checkout "$( lsof -a -p "$PPID" -d cwd -Fn 2> /dev/null | sed -n 's/^n//p' )"
fi
