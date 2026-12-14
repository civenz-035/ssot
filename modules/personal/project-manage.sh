#!/usr/bin/env bash
# ------------------------------------------------------------
# File: project-manage.sh
# ------------------------------------------------------------
my-projects(){
    local dir="$PROJECTS_DIR"
    pj=$(ls $dir)
    mapfile -t pj_name < <"$pj"
    projects=("ssot" "whatsapp-gateway" "bedrock-mantle-proxy" "personal-agent" "dice-dashboard")


for pp in "${pj_name[@]}"; do

    cn lr b --bg 235 " $pp "

done


for p in "${projects[@]}"; do
    cn lg b --bg 235 " $p "
done
}



#declare -p BEDROCK_PROXY_HOST | cut -d' ' -f3