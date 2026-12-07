#!/bin/sh
set -eu

export LOCAL="$1" REMOTE="$2"
# Let Neovim expand the paths literally, including spaces and glob characters.
# shellcheck disable=SC2016
diff_paths='`=$LOCAL` `=$REMOTE`'

if [ -n "${GIT_DIFFTOOL_DIRDIFF:-}" ]; then
    # Diffview skips symlinks. Git accepts regular copies in its temporary
    # right-hand tree and copies edits back to the worktree on exit.
    find "$REMOTE" -type l -exec sh -ec '
        for link do
            copy=$(mktemp "${link%/*}/.diffview.XXXXXX")
            cp -pL "$link" "$copy"
            mv -f "$copy" "$link"
        done
    ' sh {} +
    exec nvim -c "DiffviewDiffDirs $diff_paths"
fi

# Git uses /dev/null for the missing side of an addition or deletion.
if [ "$LOCAL" = /dev/null ] || [ "$REMOTE" = /dev/null ]; then
    empty=$(mktemp "${TMPDIR:-/tmp}/diffview-empty.XXXXXX")
    trap 'rm -f "$empty"' 0
    if [ "$LOCAL" = /dev/null ]; then
        LOCAL=$empty
    else
        REMOTE=$empty
    fi
fi

nvim -c "DiffviewDiffFiles $diff_paths"
