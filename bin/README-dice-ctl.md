# 🎲 DICE Controller (dice-ctl)

Remote management tool for dice-lab server (AWS Lightsail)
Works from any SSOT node via SSH/Tailscale

## Installation

```bash
# After running ssot bootstrap install
dice-ctl is already in ~/.local/bin/
```

## Quick Start

```bash
# Test connection
dice-ctl ping

# Show system status
dice-ctl status

# Check all services
dice-ctl status-all
```

## Commands

### System
```bash
dice-ctl status              # System status (uptime, memory, disk)
dice-ctl top                 # Show processes
dice-ctl update              # Update packages
dice-ctl reboot              # Reboot server
```

### WhatsApp Gateway (`cupid`)
```bash
dice-ctl wa status           # Bot status
dice-ctl wa start            # Start bot
dice-ctl wa stop             # Stop bot
dice-ctl wa restart          # Restart bot
dice-ctl wa logs [N]         # Show last N lines (default 50)
dice-ctl wa logs -f          # Follow logs
dice-ctl wa doctor           # Health check
dice-ctl wa shop             # Shopping list
dice-ctl wa expenses         # Expenses summary
dice-ctl wa reminders        # Reminders
dice-ctl wa cmd "/ping"      # Simulate command
```

### Bedrock Proxy
```bash
dice-ctl bedrock status      # Proxy status
dice-ctl bedrock start       # Start proxy
dice-ctl bedrock stop        # Stop proxy
dice-ctl bedrock restart     # Restart proxy
dice-ctl bedrock health      # Health check
dice-ctl bedrock models      # List available models
dice-ctl bedrock chat "Hello"   # Chat with AI
dice-ctl bedrock deepseek "Explain quantum"  # Specific model
```

### Logs
```bash
dice-ctl logs wa             # WhatsApp logs
dice-ctl logs bedrock        # Bedrock logs
dice-ctl logs system         # System logs
dice-ctl follow wa           # Follow WhatsApp logs live
```

### Deploy
```bash
dice-ctl update-code         # Pull latest code for all projects
dice-ctl restart-all         # Restart all services
dice-ctl status-all          # Show status of everything
```

### SSH
```bash
dice-ctl ssh                 # SSH into dice-lab
dice-ctl tunnel 8080         # Create SSH tunnel for port 8080
```

## Environment Variables

```bash
export DICE_HOST=dice-lab        # Hostname or IP
export DICE_USER=ubuntu          # SSH user
```

## Examples

```bash
# Quick health check from window machine
dice-ctl ping && dice-ctl status-all

# Restart WhatsApp from phone (Termux)
dice-ctl wa restart

# Check expenses from anywhere
dice-ctl wa expenses

# Chat with AI via Bedrock
dice-ctl bedrock "What is the weather?"
```
