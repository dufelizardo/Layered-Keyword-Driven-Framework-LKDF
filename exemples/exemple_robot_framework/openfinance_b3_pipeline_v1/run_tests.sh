#!/usr/bin/env bash
# Runs this example's suite with all Robot Framework reports written to its own results/ folder,
# instead of wherever the command happens to be invoked from.
# HOST_URL has no default: pass --variable HOST_URL:<url> (or run with --dryrun).
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
robot --outputdir "$here/results" "$@" "$here/test"
