# ============================================================
# ~/.bashrc — SSOT Device Profile: linux (linux)
# ============================================================
# Common startup logic lives in: profiles/_common/bashrc.sh
# Add machine/device-specific Bash overrides below if needed.
# ============================================================
export JOE_ENV="${JOE_ENV:-LINUX}"
export MY_DEVICE="${MY_DEVICE:-linux}"
export SSOT="${SSOT:-$HOME/projects/ssot}"

[[ -f "$SSOT/profiles/_common/bashrc.sh" ]] && source "$SSOT/profiles/_common/bashrc.sh"
if [ -f "/google/devshell/bashrc.google" ]; then
  source "/google/devshell/bashrc.google"
fi

# Hermes Agent command
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# maths-helper (mth, slv, calc, solve)
[ -f "/home/ubuntu/projects/maths-helper/maths.sh" ] && source "/home/ubuntu/projects/maths-helper/maths.sh"

# ML AI Code CLI
export PATH="/home/ubuntu/.mlai/bin:$PATH"

# ── SSH-Agent auto-start & key loader (reuses single agent per linux session) ──
if [[ -f "$HOME/.ssh/id_ed25519_node" ]]; then
    _ssh_agent_env="$HOME/.ssh/agent.env"
    if [[ -z "${SSH_AUTH_SOCK:-}" || ! -S "${SSH_AUTH_SOCK:-}" ]]; then
        if [[ -f "$_ssh_agent_env" ]]; then
            # shellcheck disable=SC1090
            source "$_ssh_agent_env" >/dev/null 2>&1 || true
        fi
        if [[ -z "${SSH_AUTH_SOCK:-}" || ! -S "${SSH_AUTH_SOCK:-}" ]]; then
            eval "$(ssh-agent -s | sed '/^echo /d')" >/dev/null 2>&1
            (umask 077 && printf 'export SSH_AUTH_SOCK=%q\nexport SSH_AGENT_PID=%q\n' "$SSH_AUTH_SOCK" "$SSH_AGENT_PID" > "$_ssh_agent_env")
        fi
    fi
    _key_fp="$(ssh-keygen -lf "$HOME/.ssh/id_ed25519_node" 2>/dev/null | awk '{print $2}')"
    if [[ -n "$_key_fp" ]] && ! ssh-add -l 2>/dev/null | grep -qF "$_key_fp"; then
        ssh-add "$HOME/.ssh/id_ed25519_node" >/dev/null 2>&1 || true
    fi
    unset _ssh_agent_env _key_fp
fi
