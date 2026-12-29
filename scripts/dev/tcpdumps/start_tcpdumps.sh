#!/usr/bin/env bash
#
# Starts tcpdump in all KBE game containers.
#
# Usage:
#   start_tcpdumps.sh

curr_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
source $( realpath "$curr_dir/../../init.sh" )
source $( realpath $SCRIPTS/log.sh )

# Create dump directory (if it doesn't exist)
docker exec kbe-game-supervisor mkdir -p /tmp/kbedump

# Container names
containers=(
    "kbe-game-loginapp"
    "kbe-game-cellapp-1"
    "kbe-game-baseapp-1"
    "kbe-game-cellappmgr"
    "kbe-game-baseappmgr"
    "kbe-game-dbmgr"
    "kbe-game-interfaces"
    "kbe-game-logger"
    "kbe-game-supervisor"
)

# Check that tcpdump is not already running in any container
already_running=()
for container in "${containers[@]}"; do
    if docker exec "$container" sh -c 'ps -e -o comm= | grep -qx tcpdump' >/dev/null 2>&1; then
        already_running+=("$container")
        log info "tcpdump is already running in $container"
    fi
done

if [ ${#already_running[@]} -gt 0 ]; then
    log error "Refusing to start a second instance. Stop the existing one first."
    exit 1
fi

# Start tcpdump in each container
for container in "${containers[@]}"; do
    log info "Starting tcpdump in $container..."
    docker exec \
        -d "$container" \
        /bin/bash -c '
            component_name="${KBE_COMPONENT_NAME}"
            component_id="${KBE_COMPONENT_ID}"
            ip=$(hostname -I | awk '\''{print $1}'\'')
            tcpdump -s 0 -i any -U -w "/tmp/kbedump/${component_name}-${component_id}-${ip}.pcap"
        '
done

log info "All tcpdump processes started in background."
