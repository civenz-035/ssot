<#
.SYNOPSIS
    Install and setup OpenCode + AWS Bedrock Mantle Proxy on Windows (SSOT Node).
.DESCRIPTION
    Installs Python dependencies, deploys proxy script, and writes ~/.config/opencode/opencode.jsonc.
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

function Write-Info { Write-Host "[INSTALL] $args" -ForegroundColor Cyan }
function Write-Ok   { Write-Host "[INSTALL] ✓ $args" -ForegroundColor Green }
function Write-Warn { Write-Host "[INSTALL] ⚠ $args" -ForegroundColor Yellow }
function Write-Err  { Write-Host "[INSTALL] ✗ $args" -ForegroundColor Red }

Write-Info "Setting up OpenCode + AWS Bedrock Mantle Proxy on Windows..."

$UserHome = $env:USERPROFILE
$AwsDir = Join-Path $UserHome ".aws"
$OpenCodeConfigDir = Join-Path $UserHome ".config\opencode"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (!(Test-Path $AwsDir)) {
    New-Item -ItemType Directory -Path $AwsDir -Force | Out-Null
}
if (!(Test-Path $OpenCodeConfigDir)) {
    New-Item -ItemType Directory -Path $OpenCodeConfigDir -Force | Out-Null
}
Write-Ok "Target directories verified: $AwsDir, $OpenCodeConfigDir"

$PythonCmd = Get-Command python -ErrorAction SilentlyContinue
if (!$PythonCmd) {
    $PythonCmd = Get-Command python3 -ErrorAction SilentlyContinue
}
if (!$PythonCmd) {
    Write-Err "Python is not installed or not in PATH! Please install Python 3.9+."
    exit 1
}
Write-Ok "Found Python: $($PythonCmd.Source)"

$RequiredPkgs = @("botocore")
$MissingPkgs = @()
foreach ($pkg in $RequiredPkgs) {
    & python -c "import $pkg" 2>$null
    if ($LASTEXITCODE -ne 0) {
        $MissingPkgs += $pkg
    }
}

if ($MissingPkgs.Count -gt 0) {
    Write-Warn "Installing missing Python package: $($MissingPkgs -join ' ')..."
    & python -m pip install --quiet $MissingPkgs
    Write-Ok "Python package installed successfully."
} else {
    Write-Ok "Python dependencies verified (botocore)."
}

# Copy proxy script from standalone repo ($PROJECTS_DIR/bedrock-mantle-proxy) to ~/.aws
$ProjectsDir = if ($env:PROJECTS_DIR) { $env:PROJECTS_DIR } else { Join-Path $UserHome "projects" }
$ProxyRepoScript = Join-Path $ProjectsDir "bedrock-mantle-proxy\bedrock_mantle_proxy.py"
if (Test-Path $ProxyRepoScript) {
    Copy-Item $ProxyRepoScript (Join-Path $AwsDir "bedrock_mantle_proxy.py") -Force
    Write-Ok "Proxy script copied to $AwsDir\bedrock_mantle_proxy.py"
} elseif (Test-Path (Join-Path $AwsDir "bedrock_mantle_proxy.py")) {
    Write-Warn "Standalone repo not found at $ProxyRepoScript; using existing $AwsDir\bedrock_mantle_proxy.py"
} else {
    Write-Err "Proxy script not found at $ProxyRepoScript. Clone bedrock-mantle-proxy to $UserHome\bedrock-mantle-proxy first."
    exit 1
}

# Deploy Windows start_proxy.bat launcher
$StartBat = Join-Path $AwsDir "start_proxy.bat"
$BatContent = @"
@echo off
start "" /b python "%~dp0bedrock_mantle_proxy.py"
"@
Set-Content -Path $StartBat -Value $BatContent -Encoding ascii
Write-Ok "Launcher generated at: $StartBat"

# Write opencode.jsonc
$OpencodeJsonc = Join-Path $OpenCodeConfigDir "opencode.jsonc"
$ConfigContent = @"
{
  "`$schema": "https://opencode.ai/config.json",
  "shell": "bash",
  "provider": {
    "bedrock-mantle": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Bedrock Mantle (Local SigV4)",
      "options": {
        "baseURL": "http://127.0.0.1:4098/v1",
        "apiKey": "sigv4-local"
      },
      "models": {
        "qwen.qwen3-coder-480b-a35b-instruct": {
          "name": "Qwen 3 Coder 480B (Top Coding)"
        },
        "qwen.qwen3-coder-next": {
          "name": "Qwen 3 Coder Next"
        },
        "deepseek.v3.2": {
          "name": "DeepSeek V3.2 (Latest)"
        },
        "deepseek.v3.1": {
          "name": "DeepSeek V3.1"
        },
        "moonshotai.kimi-k2.5": {
          "name": "Kimi K2.5"
        },
        "moonshotai.kimi-k2-thinking": {
          "name": "Kimi K2 Thinking (Reasoning)"
        },
        "openai.gpt-oss-120b": {
          "name": "GPT-OSS 120B (Flagship)"
        },
        "openai.gpt-oss-20b": {
          "name": "GPT-OSS 20B (Fast)"
        },
        "mistral.mistral-large-3-675b-instruct": {
          "name": "Mistral Large 3 675B"
        },
        "mistral.devstral-2-123b": {
          "name": "Devstral 2 123B (Code Specialist)"
        },
        "google.gemma-3-27b-it": {
          "name": "Google Gemma 3 27B"
        },
        "google.gemma-3-12b-it": {
          "name": "Google Gemma 3 12B"
        },
        "nvidia.nemotron-super-3-120b": {
          "name": "NVIDIA Nemotron Super 3 120B"
        },
        "nvidia.nemotron-nano-3-30b": {
          "name": "NVIDIA Nemotron Nano 3 30B"
        },
        "zai.glm-5": {
          "name": "ZAI GLM-5"
        },
        "zai.glm-4.7": {
          "name": "ZAI GLM-4.7"
        },
        "minimax.minimax-m2.5": {
          "name": "MiniMax M2.5"
        },
        "minimax.minimax-m2.1": {
          "name": "MiniMax M2.1"
        }
      }
    },
    "bedrock-mantle-us": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Bedrock Mantle US-East-1 (Local SigV4)",
      "options": {
        "baseURL": "http://127.0.0.1:4098/us-east-1/v1",
        "apiKey": "sigv4-local"
      },
      "models": {
        "qwen.qwen3-coder-480b-a35b-instruct": { "name": "Qwen 3 Coder 480B (Top Coding)" },
        "qwen.qwen3-coder-next": { "name": "Qwen 3 Coder Next" },
        "qwen.qwen3-coder-30b-a3b-instruct": { "name": "Qwen 3 Coder 30B (Fast)" },
        "qwen.qwen3-235b-a22b-2507": { "name": "Qwen 3 235B" },
        "qwen.qwen3-next-80b-a3b-instruct": { "name": "Qwen 3 Next 80B" },
        "qwen.qwen3-32b": { "name": "Qwen 3 32B" },
        "qwen.qwen3-vl-235b-a22b-instruct": { "name": "Qwen 3 VL 235B [VISION]" },
        "deepseek.v3.2": { "name": "DeepSeek V3.2 (Latest)" },
        "deepseek.v3.1": { "name": "DeepSeek V3.1" },
        "moonshotai.kimi-k2.5": { "name": "Kimi K2.5 [VISION]" },
        "moonshotai.kimi-k2-thinking": { "name": "Kimi K2 Thinking (Reasoning)" },
        "openai.gpt-oss-120b": { "name": "GPT-OSS 120B (Flagship)" },
        "openai.gpt-oss-20b": { "name": "GPT-OSS 20B (Fast)" },
        "openai.gpt-oss-safeguard-120b": { "name": "GPT-OSS Safeguard 120B" },
        "openai.gpt-oss-safeguard-20b": { "name": "GPT-OSS Safeguard 20B" },
        "mistral.mistral-large-3-675b-instruct": { "name": "Mistral Large 3 675B [VISION]" },
        "mistral.devstral-2-123b": { "name": "Devstral 2 123B (Code Specialist)" },
        "mistral.magistral-small-2509": { "name": "Magistral Small 2509" },
        "mistral.ministral-3-14b-instruct": { "name": "Ministral 3 14B" },
        "mistral.ministral-3-8b-instruct": { "name": "Ministral 3 8B" },
        "mistral.ministral-3-3b-instruct": { "name": "Ministral 3 3B" },
        "mistral.voxtral-small-24b-2507": { "name": "Voxtral Small 24B" },
        "mistral.voxtral-mini-3b-2507": { "name": "Voxtral Mini 3B" },
        "google.gemma-3-27b-it": { "name": "Google Gemma 3 27B [VISION]" },
        "google.gemma-3-12b-it": { "name": "Google Gemma 3 12B [VISION]" },
        "google.gemma-3-4b-it": { "name": "Google Gemma 3 4B [VISION]" },
        "nvidia.nemotron-super-3-120b": { "name": "NVIDIA Nemotron Super 3 120B" },
        "nvidia.nemotron-nano-3-30b": { "name": "NVIDIA Nemotron Nano 3 30B" },
        "nvidia.nemotron-nano-12b-v2": { "name": "NVIDIA Nemotron Nano 12B V2" },
        "nvidia.nemotron-nano-9b-v2": { "name": "NVIDIA Nemotron Nano 9B V2" },
        "zai.glm-5": { "name": "ZAI GLM-5" },
        "zai.glm-4.7": { "name": "ZAI GLM-4.7" },
        "zai.glm-4.7-flash": { "name": "ZAI GLM-4.7 Flash" },
        "zai.glm-4.6": { "name": "ZAI GLM-4.6" },
        "minimax.minimax-m2.5": { "name": "MiniMax M2.5" },
        "minimax.minimax-m2.1": { "name": "MiniMax M2.1" },
        "minimax.minimax-m2": { "name": "MiniMax M2" },
        "writer.palmyra-vision-7b": { "name": "Writer Palmyra Vision 7B [VISION]" },
        "anthropic.claude-opus-5-5": { "name": "Claude Opus 5.5 (US)" },
        "anthropic.claude-opus-5": { "name": "Claude Opus 5 (US)" },
        "anthropic.claude-sonnet-5": { "name": "Claude Sonnet 5 (US)" },
        "anthropic.claude-fable-5": { "name": "Claude Fable 5 (US)" },
        "anthropic.claude-opus-4-8": { "name": "Claude Opus 4.8 (US)" },
        "anthropic.claude-opus-4-7": { "name": "Claude Opus 4.7 (US)" },
        "anthropic.claude-haiku-4-5": { "name": "Claude Haiku 4.5 (US)" },
        "openai.gpt-6.2-sol": { "name": "GPT-6.2 Sol (US)" },
        "openai.gpt-6.2-astra": { "name": "GPT-6.2 Astra (US)" },
        "openai.gpt-6.1-sol": { "name": "GPT-6.1 Sol (US)" },
        "openai.gpt-6.1-terra": { "name": "GPT-6.1 Terra (US)" },
        "openai.gpt-6-sol": { "name": "GPT-6 Sol (US)" },
        "openai.gpt-6-luna": { "name": "GPT-6 Luna (US)" },
        "openai.gpt-6-astra": { "name": "GPT-6 Astra (US)" },
        "openai.gpt-5.6-sol": { "name": "GPT-5.6 Sol (US)" },
        "openai.gpt-5.6-luna": { "name": "GPT-5.6 Luna (US)" },
        "openai.gpt-5.6-terra": { "name": "GPT-5.6 Terra (US)" },
        "openai.gpt-5.5": { "name": "GPT-5.5 (US)" },
        "openai.gpt-5.4": { "name": "GPT-5.4 (US)" },
        "xai.grok-4.3": { "name": "xAI Grok 4.3 (US)" },
        "google.gemma-4-31b": { "name": "Google Gemma 4 31B (US)" },
        "google.gemma-4-26b-a4b": { "name": "Google Gemma 4 26B A4B (US)" },
        "google.gemma-4-e2b": { "name": "Google Gemma 4 E2B (US)" }
      }
    }
  },
  "mcp": {
    "browse": {
      "type": "local",
      "enabled": true,
      "command": [
        "C:\\Users\\User\\.local\\bin\\browse.exe",
        "mcp"
      ],
      "cwd": "C:\\Users\\User",
      "pool": true,
      "environment": {
        "OPENCODE_BROWSER_RUNTIME": "auto-update"
      }
    }
  }
}
"@

if (Test-Path $OpencodeJsonc) {
    Copy-Item $OpencodeJsonc "$OpencodeJsonc.bak" -Force
    Write-Info "Existing config backed up to $OpencodeJsonc.bak"
}
Set-Content -Path $OpencodeJsonc -Value $ConfigContent -Encoding utf8
Write-Ok "OpenCode configuration updated at: $OpencodeJsonc"

# Test Proxy Health
$Health = $null
try {
    $Health = Invoke-RestMethod -Uri "http://127.0.0.1:4098/health" -TimeoutSec 2 -ErrorAction Stop
} catch {
    Write-Info "Starting proxy in background..."
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", $StartBat -WindowStyle Hidden
    Start-Sleep -Seconds 2
    try {
        $Health = Invoke-RestMethod -Uri "http://127.0.0.1:4098/health" -TimeoutSec 5 -ErrorAction Stop
    } catch {
        Write-Warn "Proxy started but could not confirm health. Please ensure AWS credentials (~/.aws/credentials) exist."
    }
}

if ($Health -and $Health.status -eq "ok") {
    Write-Ok "Bedrock Mantle Proxy is active and healthy on http://127.0.0.1:4098"
}

Write-Host "Setup Complete! OpenCode is ready with Bedrock Mantle." -ForegroundColor Green
