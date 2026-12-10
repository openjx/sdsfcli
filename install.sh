#!/bin/sh
##############################################################################
#                                                                            #
# Copyright 2025, jamfoss.com                                                #
#                                                                            #
#  Licensed under the Apache License, Version 2.0 (the "License");           #
#  you may not use this file except in compliance with the License.          #
#  You may obtain a copy of the License at                                   #
#                                                                            #
#     http://www.apache.org/licenses/LICENSE-2.0                             #
#                                                                            #
#  Unless required by applicable law or agreed to in writing,                #
#  software distributed under the License is distributed on an               #
#  "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND,              #
#  either express or implied. See the License for the specific               #
#  language governing permissions and limitations under the                  #
#  License.                                                                  #
#                                                                            #
##############################################################################
#                                                                            #
# Program: install                                        Date: 2026-09-16   #
# Version: 2.1.0                                                             #
# File: install.sh                                                           #
# Author: JX, dev@jamfoss.com                                                #
#                                                                            #
# Purpose: Sets up `sdsfcli` and `sdsfcli-json` as runnable command names,   #
#   in place, straight from this repository - no copying files elsewhere,    #
#   no new directories created anywhere on the system. z/OS USS has no       #
#   universal, already-on-PATH location for custom tools the way /usr/       #
#   local/bin is on other UNIX systems, so this deliberately does NOT try    #
#   to invent one.                                                           #
#                                                                            #
#   bin/ vs scripts/: bin/ contains ONLY symlinks (the public, PATH-facing   #
#   interface); scripts/ contains the real implementation files, including   #
#   sdsfcli-json.sh and its csv2json.jq dependency - csv2json.jq is a jq     #
#   filter, not a standalone executable, so it never gets a bin/ symlink     #
#   of its own.                                                              #
#                                                                            #
#   What it actually does:                                                   #
#     1. Creates two symlinks INSIDE the bin/ directory (created if it       #
#        doesn't already exist):                                             #
#          bin/sdsfcli      -> ../sdsfcli.rexx                               #
#          bin/sdsfcli-json -> ../scripts/sdsfcli-json.sh                    #
#        sdsfcli-json.sh resolves its own real location (following the       #
#        symlink back to scripts/) to find csv2json.jq alongside itself -    #
#        see the comment in scripts/sdsfcli-json.sh for why a plain          #
#        `dirname "$0"` isn't enough once bin/ and scripts/ are different    #
#        directories.                                                        #
#     2. Offers (with an explicit y/N confirmation, never silently) to       #
#        append one PATH line for bin/ to $HOME/.profile, so both            #
#        names become real, PATH-resolvable commands usable from anywhere    #
#        - including from automation (Ansible, cron, other scripts) which    #
#        a plain shell alias would NOT work for, since aliases are an        #
#        interactive-shell feature and are never inherited by child          #
#        processes or non-interactive shells.                                #
#                                                                            #
# Usage: install.sh [--no-profile] [-h|--help]                               #
#   --no-profile   Create the symlinks, but only print the PATH line to      #
#                  add yourself instead of offering to append it.            #
#                                                                            #
# Compatibility: POSIX sh. Written for z/OS USS but has no z/OS-specific     #
#   dependencies itself (it only creates symlinks and edits a text file) -   #
#   runs fine anywhere for staging/testing, though sdsfcli.rexx itself       #
#   only works on a real z/OS system.                                        #
#                                                                            #
##############################################################################

set -eu

NO_PROFILE=0

usage() {
    cat <<EOF
Usage: $0 [--no-profile] [-h|--help]

Sets up 'sdsfcli' and 'sdsfcli-json' as runnable commands, in place, from
this repository - no files copied elsewhere, no new directories created
outside the repo itself.

  1. Creates bin/sdsfcli and bin/sdsfcli-json as symlinks to
     ../sdsfcli.rexx and ../scripts/sdsfcli-json.sh respectively.
  2. Offers to append a PATH line for bin/ to \$HOME/.profile (asks
     first; never done silently).

Options:
  --no-profile   Create the symlinks, but only print the PATH line to add
                 yourself instead of offering to append it to .profile.
  -h, --help     Show this help message and exit
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --no-profile)
            NO_PROFILE=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "error: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

# Resolve this script's own directory so it can be run from anywhere
# (e.g. `sh /path/to/sdsfcli/install.sh`), not just from inside the repo.
self="$0"
case "$self" in
    */*) ;;
    *) self=$(command -v "$self" 2>/dev/null) || self="$0" ;;
esac
REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$self")" && pwd)
BIN_DIR="$REPO_DIR/bin"
SCRIPTS_DIR="$REPO_DIR/scripts"

for required in "$REPO_DIR/sdsfcli.rexx" "$SCRIPTS_DIR/sdsfcli-json.sh" "$SCRIPTS_DIR/csv2json.jq"; do
    if [ ! -f "$required" ]; then
        echo "error: expected file not found: $required" >&2
        echo "  (is install.sh still located at the root of the sdsfcli repo?)" >&2
        exit 1
    fi
done

# This is a portability check for sdsfcli.rexx itself, not for this
# installer - creating symlinks and editing .profile works fine on any
# POSIX system, but sdsfcli only actually functions on a real z/OS system
# with SDSF available.
os_name=$(uname -s 2>/dev/null || echo unknown)
if [ "$os_name" != "OS/390" ]; then
    echo "warning: this does not look like z/OS USS (uname -s = '$os_name')." >&2
    echo "         sdsfcli itself only works against a real SDSF interface;" >&2
    echo "         setting up the aliases anyway, in case this is intentional" >&2
    echo "         (e.g. staging the setup from a different system)." >&2
    echo "" >&2
fi

mkdir -p "$BIN_DIR"

ln -sf ../sdsfcli.rexx "$BIN_DIR/sdsfcli"
echo "linked: $BIN_DIR/sdsfcli -> ../sdsfcli.rexx"
ln -sf ../scripts/sdsfcli-json.sh "$BIN_DIR/sdsfcli-json"
echo "linked: $BIN_DIR/sdsfcli-json -> ../scripts/sdsfcli-json.sh"
echo ""

PATH_LINE="export PATH=\"$BIN_DIR:\$PATH\""

case ":${PATH:-}:" in
    *":$BIN_DIR:"*)
        echo "$BIN_DIR is already on your \$PATH - 'sdsfcli' and 'sdsfcli-json' are ready to use."
        exit 0
        ;;
esac

if [ "$NO_PROFILE" -eq 1 ]; then
    echo "$BIN_DIR is not currently on your \$PATH."
    echo "Add this line to \$HOME/.profile yourself to fix that:"
    echo ""
    echo "    $PATH_LINE"
    exit 0
fi

PROFILE="$HOME/.profile"
MARKER="# added by sdsfcli/install.sh"

if [ -f "$PROFILE" ] && grep -qF "$MARKER" "$PROFILE" 2>/dev/null; then
    echo "$PROFILE already has a PATH entry from a previous install.sh run - leaving it alone."
    echo "If 'sdsfcli'/'sdsfcli-json' still aren't found, start a new shell session (or re-source ~/.profile)."
    exit 0
fi

echo "$BIN_DIR is not currently on your \$PATH."
echo "This can add the following line to $PROFILE for you:"
echo ""
echo "    $PATH_LINE"
echo ""
printf 'Add it now? [y/N] '
read -r confirm
case "$confirm" in
    y|Y)
        {
            echo ""
            echo "$MARKER"
            echo "$PATH_LINE"
        } >> "$PROFILE"
        echo "done. Start a new shell session (or run: . $PROFILE) to pick it up."
        ;;
    *)
        echo "skipped. Add this line to $PROFILE yourself whenever you're ready:"
        echo ""
        echo "    $PATH_LINE"
        ;;
esac
