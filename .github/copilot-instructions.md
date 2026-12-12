# SSOT — Copilot Instructions

## Project Overview

SSOT (Single Source of Truth) is a personal command center for managing shell configurations, SSH/Tailscale mesh networking, encrypted secrets vault, and cross-device file synchronization. It runs across multiple environments: Termux, MuMu, OPPO, WSL, WSL2, Git Bash, MSYS2, and AcodeX.

## Architecture

### Core Loading Sequence

The system loads in a specific order. Understanding this is critical for debugging:

```
~/.bashrc or ~/.zshrc
    └── profiles/_common/bashrc.sh
            └── joe.sh (main entry point)
                    ├── core/runtime/helper.sh  (utility functions)
                    ├── core/01-colors.sh       (color engine)
                    ├── core/00-env.sh          (environment variables)
                    ├── core/node-mesh.sh       (node registry & mesh)
                    ├── core/ssh-config.sh      (SSH configuration)
                    ├── core/aliases.sh         (shell aliases)
                    └── modules/*               (lazy-loaded on demand)
```

### Key Directories

| Directory | Purpose |
|-----------|---------|
| `core/` | Core engine files loaded eagerly at startup |
| `modules/` | Feature modules (system, dev, file-manager, personal) — lazy-loaded |
| `profiles/` | Per-device `.bashrc`/`.zshrc` configurations |
| `bootstrap/` | Installation, node registration, and encrypted vault |
| `bin/` | Standalone CLI tools symlinked to `~/.local/bin` |
| `plugins/` | Optional enhancements (themes, colors) |

### Environment Detection

`JOE_ENV` determines the current device context. Set in `~/.env` (line 1):

```
TERMUX | MUMU | OPPO | REDMI | WSL | WSL2 | GIT-BASH | MSYS2 | ACODEX | DICE-LAB
```

All path resolution and feature toggles derive from this variable. Never hardcode paths — use variables from `core/00-env.sh`.

## Key Conventions

### SSOT Variable Rule

**Never create a new environment variable if it already exists in `core/00-env.sh`.** Check that file first. Hardcoding paths is forbidden.

### Node Registry

Nodes are registered via drop-in files in `bootstrap/nodes/<name>.node.env`. Each defines:

```bash
NODE_<NAME>_HOST=<tailscale_hostname_or_ip>
NODE_<NAME>_USER=<ssh_user>
NODE_<NAME>_PORT=<ssh_port>
NODE_<NAME>_IP=<tailscale_ip>
```

Use `ssot_node_resolve <name>` to get node details programmatically. Do not hardcode IPs.

### SSH Port Registry

Standard ports (defined in `core/node-mesh.sh`):

| Node | SSH Port |
|------|----------|
| window | 22 |
| wsl | 2222 |
| wsl2 | 2223 |
| termux | 8022 |
| mumu | 8020 |
| oppo | 8023 |
| redmi | 8024 |
| acodex | 8021 |

### Cross-Platform Path Resolution

When transferring files between nodes, path format matters:

- **window (Git Bash/MSYS2)**: Use `/c/Users/...` format (never `C:\...`)
- **wsl/wsl2**: Use `/mnt/c/...` for Windows paths
- **termux/mumu/oppo**: Use native Linux/Android paths

Use `path_to_win()` and `path_to_wsl()` helpers from `core/node-mesh.sh`.

### Module Loading

Modules in `modules/` are lazy-loaded by category. To add a new function:

1. Create `modules/<category>/<name>.sh`
2. Run `pp` (refresh shell) — auto-discovered

Do not manually source module files in `joe.sh` or `aliases.sh`.

### Secrets Management

- **Machine-specific config**: `~/.env` (never in vault or git)
- **Shared secrets**: `~/.env.secret` (encrypted in `bootstrap/vault/.env.enc`)

Use `vault` command to manage encrypted secrets:

```bash
vault status          # Check vault state
vault unlock          # Decrypt to ~/.env.secret
vault lock            # Encrypt back
vault set KEY value   # Add/update secret
```

## Common Commands

| Command | Purpose |
|---------|---------|
| `pp` | Reload shell configuration (clear + source) |
| `qpp` | Quick reload (no clear) |
| `db` / `dashboard` | System status dashboard |
| `ns` / `node-status` | Show mesh network status |
| `ms status` | Mesh sync status across nodes |
| `vault` | Manage encrypted secrets |
| `fm help` | File manager CLI |
| `gt` | Git toolkit for multi-repo operations |
| `wtf <cmd>` | Show where a command/function is defined |

## Installation

```bash
git clone https://github.com/civenz-035/ssot.git ~/ssot
bash ~/ssot/install.sh <device>
```

Valid devices: `termux`, `mumu`, `oppo`, `wsl`, `wsl2`, `git-bash`, `msys2`, `acodex`, `userland`

## WSL-Specific Notes

When both `Ubuntu` (wsl) and `Ubuntu-22.04` (wsl2) share a mirrored network namespace, they require separate Tailscale configurations:

- wsl: kernel TUN + UDP 41643 + sshd 2222
- wsl2: userspace-networking + port 41642 + sshd 2223

Run `tailscale-separate.sh` after fresh WSL installs. See `.github/skills/mesh-repair/SKILL.md` for troubleshooting.

## Skills

Two Copilot skills are available for mesh operations:

- **mesh-repair**: Diagnose and repair SSH/Tailscale mesh issues
- **ssot-node-onboard**: Add new devices to the mesh network
