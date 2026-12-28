#!/usr/bin/env bash
# ------------------------------------------------------------
# File: adb-helper.sh
# ------------------------------------------------------------
# Wireless ADB connect + screen mirror (lazy-loaded by lazy_load.sh)
#
# Usage:  adb-helper <ip:port>
# Example: adb-helper 100.110.26.16:41867
#
# Get ip:port from Android:
#   Settings > Developer Options > Wireless Debugging
# ------------------------------------------------------------

adb-helper() {
    local ip_port="${1:-}"

    if [[ -z "$ip_port" || "$ip_port" == "-h" || "$ip_port" == "--help" ]]; then
        echo "Usage: adb-helper <ip:port>"
        echo "Example: adb-helper 100.110.26.16:41867"
        echo "Get ip:port: Android > Settings > Developer Options > Wireless Debugging"
        return 0
    fi

    echo "-> Connecting: $ip_port"
    adb connect "$ip_port" || return $?

    echo "-> Mirroring..."
    scrcpy -s "$ip_port"
}
