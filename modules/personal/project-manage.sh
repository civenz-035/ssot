#!/usr/bin/env bash
# ------------------------------------------------------------
# File: project-manage.sh
# ------------------------------------------------------------

projects=("ssot" "whatsapp-gateway" "bedrock-mantle-proxy" "personal-agent" "dice-dashboard")
ssot_(){
for p in "${projects[@]}"; do
    cn lg b --bg 235 " $p "
done
}

#declare -p BEDROCK_PROXY_HOST