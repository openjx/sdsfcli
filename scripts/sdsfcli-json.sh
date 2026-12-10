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
                                                                             #
# Purpose: Convert SDSF control block output to JSON using sdsfcli and       #
#   jq. Invokes sdsfcli in CSV mode for a given SDSF panel prefix, then      #
#   pipes the output through the csv2json.jq filter to produce a JSON        #
#   array of objects.                                                        #
#                                                                            #
# Usage: sdsfcli-json.sh [OPTIONS] SDSF_PREFIX                               #
#   SDSF_PREFIX is the panel filter passed to sdsfcli -p (e.g. ST, DA).      #
#                                                                            #
# Compatibility: z/OS USS /bin/sh. Requires sdsfcli and jq.                  #
#                                                                            #
##############################################################################

SCRIPT_NAME="$(basename "$0")"
VERSION="1.0.0"
DEBUG="false"
VERBOSE="false"
DRY_RUN="false"

SDSF_PREFIX=""
VIEW="wide"
JQ_FILTER=""

# Look for csv2json.jq alongside the REAL copy of this script by default -
# not alongside wherever it was invoked from. install.sh symlinks this
# script in as bin/sdsfcli-json, which lives in a different directory than
# this file's real location (scripts/, next to the real csv2json.jq), so
# a plain `dirname "$0"` would resolve to bin/ and never find the filter.
# Resolve symlinks by hand (readlink -f is not POSIX and isn't available
# on every system) to find this script's true physical directory first:
self="$0"
case "$self" in
    */*) ;;
    *) self=$(command -v "$self" 2>/dev/null) || self="$0" ;;
esac
while [ -L "$self" ]; do
    link=$(readlink "$self")
    case "$link" in
        /*) self="$link" ;;
        *) self="$(dirname "$self")/$link" ;;
    esac
done
DEFAULT_JQ_FILTER="$(dirname "$self")/csv2json.jq"

usage() {
    cat << EOF
$SCRIPT_NAME - Convert SDSF panel output to JSON.

Usage: $SCRIPT_NAME [OPTIONS] SDSF_PREFIX

ARGUMENTS:
    SDSF_PREFIX     SDSF panel filter prefix (e.g. ST for started tasks, DA for active jobs)

OPTIONS:
    --view VIEW            sdsfcli view mode (default: wide)
    --filter FILE          Path to jq filter file (default: csv2json.jq alongside this script)
    -n, --dry-run          Show the command that would be executed without running it
    -v, --verbose          Enable verbose output
    -d, --debug            Enable debug output
    -h, --help             Show this help message
    --version              Show version information

EXAMPLES:
    $SCRIPT_NAME ST                         # List started tasks as JSON
    $SCRIPT_NAME DA                         # List active jobs as JSON
    $SCRIPT_NAME -n ST                      # Dry run: show command without executing
    $SCRIPT_NAME --view normal ST           # Use normal (non-wide) view

ENVIRONMENT VARIABLES:
    SCRIPT_DEBUG=1         Enable debug mode
    SCRIPT_VERBOSE=1       Enable verbose mode

EXIT CODES:
    0    Success
    1    General error
    2    Invalid arguments
    3    Required file not found
    5    Not running in a z/OS USS environment
    127  Required command not found

EOF
}

version() {
    echo "$SCRIPT_NAME version $VERSION"
}

error_exit() {
    exit_code="${2:-1}"
    echo "error: $1" >&2
    exit "$exit_code"
}

warning() {
    echo "warning: $1" >&2
}

info() {
    if [ "$VERBOSE" = "true" ]; then
        echo "$1"
    fi
}

debug() {
    if [ "$DEBUG" = "true" ]; then
        echo "_> Debug: $1" >&2
    fi
}

validate_zos_environment() {
    debug "Validating z/OS USS environment"
    os_name="$(uname -s 2>/dev/null)"
    if [ "$os_name" != "OS/390" ]; then
        error_exit "This script is intended for z/OS USS (got uname -s = '$os_name')" 5
    fi
    debug "Confirmed running under z/OS USS"
}

validate_environment() {
    debug "Validating environment"

    validate_zos_environment

    required_commands="sdsfcli jq"
    for cmd in $required_commands; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            error_exit "command not found: '$cmd'" 127
        fi
    done

    if [ -n "$SCRIPT_DEBUG" ] && [ "$SCRIPT_DEBUG" != "0" ]; then
        DEBUG="true"
        debug "Debug mode enabled via environment variable"
    fi

    if [ -n "$SCRIPT_VERBOSE" ] && [ "$SCRIPT_VERBOSE" != "0" ]; then
        VERBOSE="true"
        info "Verbose mode enabled via environment variable"
    fi
}

validate_arguments() {
    debug "Validating arguments"

    JQ_FILTER="${JQ_FILTER:-$DEFAULT_JQ_FILTER}"

    if [ -z "$SDSF_PREFIX" ]; then
        error_exit "SDSF prefix is required. Use -h for help." 2
    fi

    if [ ! -f "$JQ_FILTER" ]; then
        error_exit "jq filter file not found: $JQ_FILTER" 3
    fi

    debug "SDSF prefix: $SDSF_PREFIX"
    debug "View mode:   $VIEW"
    debug "jq filter:   $JQ_FILTER"
}

cleanup() {
    debug "Performing cleanup"
}

main() {
    trap cleanup EXIT INT TERM

    validate_environment

    while [ $# -gt 0 ]; do
        case "$1" in
            --view)
                if [ -z "$2" ]; then
                    error_exit "option $1 requires an argument" 2
                fi
                VIEW="$2"
                shift 2
                ;;
            --filter)
                if [ -z "$2" ]; then
                    error_exit "option $1 requires an argument" 2
                fi
                JQ_FILTER="$2"
                shift 2
                ;;
            -n|--dry-run)
                DRY_RUN="true"
                shift
                ;;
            -v|--verbose)
                VERBOSE="true"
                shift
                ;;
            -d|--debug)
                DEBUG="true"
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            --version)
                version
                exit 0
                ;;
            -*)
                error_exit "Unknown option: $1. Use -h for help." 2
                ;;
            *)
                if [ -z "$SDSF_PREFIX" ]; then
                    SDSF_PREFIX="$1"
                else
                    error_exit "Too many arguments. Use -h for help." 2
                fi
                shift
                ;;
        esac
    done

    validate_arguments

    if [ "$DEBUG" = "true" ]; then
        echo "Script Configuration:"
        echo "  SDSF Prefix: $SDSF_PREFIX"
        echo "  View Mode:   $VIEW"
        echo "  jq Filter:   $JQ_FILTER"
        echo "  Dry Run:     $DRY_RUN"
        echo "  Verbose:     $VERBOSE"
        echo "  Debug:       $DEBUG"
        echo ""
    fi

    if [ "$DRY_RUN" = "true" ]; then
        echo "[dry-run] would execute: sdsfcli -p=$SDSF_PREFIX -c --view=$VIEW | jq -R -M -s -f $JQ_FILTER"
        exit 0
    fi

    info "Collecting SDSF output for prefix: $SDSF_PREFIX"
    sdsfcli -p="$SDSF_PREFIX" -c --view="$VIEW" | jq -R -M -s -f "$JQ_FILTER"
}

main "$@"
exit $?
