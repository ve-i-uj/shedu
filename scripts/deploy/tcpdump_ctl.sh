#!/bin/bash
#
# Управление tcpdump в контейнере компонента KBEngine.
# Подключается через source из start_component.sh.
#
# Активируется переменной окружения DEBUG_TCPDUMP_ON_START.
# Дампы пишутся в /tmp/kbedump (должен быть примонтирован через
# docker-compose.override.yml, см. scripts/dev/tcpdumps/add_pcap_volumes.sh).
#

TCPDUMP_PID=""

tcpdump_enabled() {
    [ -n "${DEBUG_TCPDUMP_ON_START}" ]
}

start_tcpdump_if_needed() {
    tcpdump_enabled || return 0

    local dump_dir="/tmp/kbedump"
    if [ ! -d "$dump_dir" ]; then
        log warn "Directory $dump_dir is not mounted. Run add_pcap_volumes.sh and restart the game. Skip tcpdump."
        return 0
    fi

    if ! command -v tcpdump >/dev/null 2>&1; then
        log warn "tcpdump is not found in PATH. Skip tcpdump."
        return 0
    fi

    local ip
    ip=$(hostname -I | awk '{print $1}')
    local dump_file="${dump_dir}/${KBE_COMPONENT_NAME}-${KBE_COMPONENT_ID}-${ip}.pcap"

    log info "DEBUG_TCPDUMP_ON_START is set. Starting tcpdump -> $dump_file"
    tcpdump -s 0 -i any -U -w "$dump_file" &
    TCPDUMP_PID=$!
    log info "tcpdump started (pid=$TCPDUMP_PID)"
}

stop_tcpdump_if_running() {
    if [ -n "$TCPDUMP_PID" ] && kill -0 "$TCPDUMP_PID" 2>/dev/null; then
        log info "Stopping tcpdump (pid=$TCPDUMP_PID)"
        kill -TERM "$TCPDUMP_PID" 2>/dev/null
        wait "$TCPDUMP_PID" 2>/dev/null
        log info "tcpdump stopped"
    fi
}
