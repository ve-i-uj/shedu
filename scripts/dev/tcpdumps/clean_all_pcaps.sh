#!/usr/bin/env bash
#
# Removes all pcap files from /tmp/kbedump (or from the directory passed as an argument).
#
# Usage:
#   clean_all_pcaps.sh [directory]

curr_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
source $( realpath "$curr_dir/../../init.sh" )
source $( realpath $SCRIPTS/log.sh )

DIR="${1:-/tmp/kbedump}"
log info "Cleaning pcaps in directory: $DIR"

if [ ! -d "$DIR" ]; then
    log info "Directory not found, skipping: $DIR"
    exit 0
fi

# Check for emptiness: if there is nothing inside, there is nothing to clean
if [ -z "$(ls -A "$DIR")" ]; then
    log info "Directory is empty, nothing to clean: $DIR"
    exit 0
fi

log info "Running removal via alpine:latest"
if docker run --rm -v "$DIR:$DIR" alpine:latest \
        sh -c "rm -rf '$DIR'/*"; then
    log info "Removal completed successfully"
else
    log error "Failed to remove $DIR/*"
    exit 1
fi
