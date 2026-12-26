# ============================================================
# SSOT multi-port SSH wrapper guard (ports 23/24: Git Bash / MSYS2)
# sshd launches ForceCommand via pwsh -c "win-ssh-shell.cmd <target>".
# Skip this profile for that invocation only: no PowerShell banner and
# no Windows-style $env:SSOT leaking into the bash session.
# ============================================================
if ([Environment]::GetCommandLineArgs() -match '[\\/]win-ssh-shell\.cmd$') {
    return
}

# ============================================================
# Non-interactive / SSH command guard (clean stdout for rsync/scp/git)
# ============================================================
if ([Console]::IsOutputRedirected -or [Console]::IsInputRedirected) {
    return
}

$env:JOE_ENV = "WINDOWS"
. "$HOME\powershellscripts\joe.ps1"

cd
function pp {
	.$profile
}

#-----------------------------------------wsl path ----------------------------------------
function wl {
    param([string]$Path)
    wsl wslpath -w $Path
}
#-------------------------------------- win path ------------------------------------------
function ws {
    param([string]$Path)
    wsl wslpath -u $Path
}



#--------------------------------------------------------------------------------
function nx {
	wl /home/nexus_vault/scripts/nexus-panel.sh
}
#--------------------------------------------------------------------------------

function claudepx {

	$env:PROXY_TARGET_MODEL = "deepseek-v4-flash"
	pwsh -File C:\Users\User\.claude\start-proxy.ps1
}

function muesc {

    taskkill /F /IM MuMuNxMain.exe
    taskkill /F /IM MuMuPlayer.exe
    taskkill /F /IM NemuPlayer.exe
}

function mook {

	hermes -p mook dashboard --host 0.0.0.0 --port 2000 --isolated
}

function gb {
	& 'C:/Program Files/Git/bin/bash.exe' --login -i
}
# maths-helper (mth, slv, calc, solve)
if (Test-Path "$HOME\.maths-helper\maths.ps1") { . "$HOME\.maths-helper\maths.ps1" }

function Invoke-LinkManager {
    [CmdletBinding()]
    param (
        [Parameter(Position=0)]
        [string]$Action,

        [Parameter(Position=1)]
        [string]$Directory
    )

    switch -Regex ($Action) {
        '^(-r|relink)$' {
            $ssotDir = if ($env:SSOT) { $env:SSOT } else { Join-Path $env:USERPROFILE "ssot" }
            $nodeHost = if ($env:NODE_HOST) { $env:NODE_HOST } else { 
                if ($env:JOE_ENV) { $env:JOE_ENV.ToLower() } else { "wsl2" }
            }

            if (-not (Test-Path -Path $ssotDir -PathType Container)) {
                Write-Host "SSOT directory not found: $ssotDir"
                return
            }

            # Mapping Target (Symlink) -> Source
            $links = [ordered]@{
                (Join-Path $env:USERPROFILE ".bashrc")                  = "$ssotDir\profiles\git-bash\.bashrc"
                (Join-Path $env:USERPROFILE ".zshrc")                   = "$ssotDir\profiles\git-bash\.zshrc"
                (Join-Path $env:USERPROFILE ".local\bin\joe")           = "$ssotDir\joe.sh"
                (Join-Path $env:USERPROFILE ".local\bin\node-status")   = "$ssotDir\bootstrap\nodes\node-status.sh"
                (Join-Path $env:USERPROFILE ".local\bin\shared")        = "$ssotDir\tools\sync_shared.sh"
                (Join-Path $env:USERPROFILE ".local\bin\env")           = "$ssotDir\bootstrap\templates\env"
                "$ssotDir\.env"                                         = Join-Path $env:USERPROFILE ".env"
                "$ssotDir\.env.secret"                                  = Join-Path $env:USERPROFILE ".env.secret"
            }

            # 1. Clean State
            foreach ($target in $links.Keys) {
                $targetPath = $target.Replace($env:USERPROFILE, "~")
                if (Test-Path -Path $target) {
                    $item = Get-Item -Path $target -Force
                    if ($item.LinkType -or $item.Attributes.HasFlag([System.IO.FileAttributes]::ReparsePoint)) {
                        Remove-Item -Path $target -Force
                        Write-Host "cleaned symlink: $targetPath"
                    } else {
                        Write-Host "skip non-symlink (preserving file): $targetPath"
                    }
                }
            }

            # 2. Ensure target directory exists
            $binDir = Join-Path $env:USERPROFILE ".local\bin"
            if (-not (Test-Path -Path $binDir)) {
                New-Item -ItemType Directory -Path $binDir -Force | Out-Null
            }

            # 3. Re-link
            foreach ($entry in $links.GetEnumerator()) {
                $target = $entry.Key
                $source = $entry.Value
                $sourcePath = $source.Replace($env:USERPROFILE, "~")
                $targetPath = $target.Replace($env:USERPROFILE, "~")

                if (Test-Path -Path $source) {
                    New-Item -ItemType SymbolicLink -Path $target -Value $source -Force | Out-Null
                    Write-Host "done symlink $sourcePath -> $targetPath"
                } else {
                    Write-Host "source not found: $sourcePath"
                }
            }
        }

        '^(-c|check)$' {
            if ([string]::IsNullOrWhiteSpace($Directory) -or -not (Test-Path -Path $Directory -PathType Container)) {
                Write-Host "Error: Please specify a valid directory. (e.g. link_ check /path/to/dir)"
                return
            }

            $symlinks = Get-ChildItem -Path $Directory -Force | Where-Object { 
                $_.Attributes.HasFlag([System.IO.FileAttributes]::ReparsePoint) 
            }

            if (-not $symlinks) {
                Write-Host "No links found in $Directory"
                return
            }

            $count = 0
            foreach ($link in $symlinks) {
                $target = $link.Target
                $linkDisplay = $link.FullName.Replace($env:USERPROFILE, "~")
                $targetDisplay = if ($target) { $target.Replace($env:USERPROFILE, "~") } else { "UNKNOWN" }

                if (Test-Path -Path $link.FullName) {
                    Write-Host "$linkDisplay -> $targetDisplay"
                } else {
                    Write-Host "$linkDisplay -> $targetDisplay [BROKEN]"
                }
                $count++
            }
            Write-Host "Total links: $count"
        }

        '^(-s|--show|-ssot|--ssot)$' {
            Write-Host "Usage: Invoke-LinkManager -Action check -Directory <path>"
        }

        default {
            Write-Host "Usage: Invoke-LinkManager {-r|relink | -c|check <directory> | -s|--show|-ssot|--ssot}"
        }
    }
}
Set-Alias -Name link_ -Value Invoke-LinkManager -Scope Global

function link_bashrc {
	fm link $HOME/ssot/profiles/git-bash/.bashrc $HOME/.bashrc
}





# Set Environment Variable
$env:SSOT = "$HOME\ssot"
$env:dcf_ = "$env:SSOT\dice.env"

# Define Function and Alias
function Invoke-DicePy {
    & "$HOME\AppData\Local\Programs\Python\Python39\python.exe" "$env:SSOT\roll.py" $args
}
Set-Alias -Name dicepy -Value Invoke-DicePy

function Invoke-DICE-CONFIGS {
	notepad "$env:dcf_"
}
Set-Alias -Name dcf -Value Invoke-DICE-CONFIGS

# ==============================================================================
# Environment Variables & Executable Paths Setup
# ==============================================================================

# 1. กำหนด Root Directory ของ Dice Simulator System
$env:DICE_SIM_DIR = Join-Path $HOME "DICE_SIM_DIR"

# 2. กำหนด Path สำหรับ Python (ตรวจสอบว่ามีไฟล์อยู่จริงหรือไม่)
$defaultPyPath = "$env:LOCALAPPDATA\Programs\Python\Python39\python.exe"

if (Test-Path $defaultPyPath) {
    $env:_py = $defaultPyPath
} else {
    # Fallback กรณีใช้ Python จาก System PATH
    $env:_py = (Get-Command python -ErrorAction SilentlyContinue).Source
}

# 3. เพิ่ม Path ของ bin เข้าไปยัง System PATH ของ Session (ช่วยให้เรียกใช้สคริปต์ได้โดยตรง)
$diceBinDir = Join-Path $env:DICE_SIM_DIR "bin"
if ($env:PATH -notlike "*$diceBinDir*") {
    $env:PATH = "$diceBinDir;$env:PATH"
}

function d {
    param(
        [string]$Type,
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$ArgsList
    )

    $diceDir = Join-Path $env:DICE_SIM_DIR "bin"

    switch ($Type) {
        { $_ -in '-sh', '--bash' } {
            bash (Join-Path $diceDir "roll.sh") @ArgsList
        }
        { $_ -in '-py', '--python' } {
            & $env:_py (Join-Path $diceDir "roll.py") @ArgsList
        }
        { $_ -in '-cc', '--cals' } {
            & $env:_py (Join-Path $diceDir "roll.py") calc @ArgsList
        }
        { $_ -in '-sv', '--server' } {
            Push-Location $env:DICE_SIM_DIR
            try {
                & $env:_py "server/dice-server.py"
            } finally {
                Pop-Location
            }
        }
        { $_ -in '-h', '--help' } {
            if (Get-Command banner_ -ErrorAction SilentlyContinue) {
                banner_
            } else {
                Write-Host "banner_ command not found." -ForegroundColor Yellow
            }
        }
        Default {
            Write-Host "Unknown option: $Type" -ForegroundColor Red
        }
    }
}



# ez_colors
Import-Module ez_colors -ErrorAction SilentlyContinue

