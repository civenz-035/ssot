#!/usr/bin/env bash
# ------------------------------------------------------------
# File: 001-project-env.sh
# ------------------------------------------------------------
# env var in joe's project such as any dir short cut including all joe's personal aliasses

export sim="$DICE_SIM_DIR"
export mhp="$MATHS_HELPER_DIR"
export CODETRANS_DIR="${CODETRANS_DIR:-$PROJECTS_DIR/codetrans}"
export agt="$HOME/agent"
export wbot="$PROJECTS_DIR/whatsapp-gateway"
export cupid="$PROJECTS_DIR/whatsapp-gateway"
export bd_proxy="$PROJECTS_DIR/bedrock-mantle-proxy"
export dice_dir="$PROJECTS_DIR/dice-dashboard"
export ddb="$dice_dir"
export cupid_dir="$HOME/projects/cupid-gateway"
export cpd="$cupid_dir"
export noneit_agent_dir="$PROJECTS_DIR/noneit-agent"
export nit="$noneit_agent_dir"


# -------------------------------------------------------------------
# aliasses section
# -------------------------------------------------------------------
alias hmp='cd "$hmp"'
alias ssot='cd "$SSOT" && pwd'
alias cdrp='cd "$SSOT" && cn 45 b "$PWD"'
alias sim='cd "$sim" && pwd'
alias cdd='cd "$DICE_SIM_DIR" && pwd'
alias mhp='cd "$mhp" && pwd'
alias dbp='cd "$DASHBOARD_DIR"'
alias sdc='cd "$SDCARD_PATH" && pwd'
alias cdboom='cd "$boom"'
alias bkboom='cd "$bk_boom"'
alias dl="ssh dice-lab"
alias agd='cd "$agd" && pwd'
alias ddb='cd "$dice_dir" && pwd'
alias cpd='cd "$cpd" && pwd'
alias nit='cd "$nit" && pwd'