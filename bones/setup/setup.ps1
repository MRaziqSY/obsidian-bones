# obsidian-bones setup for Windows 10/11 (started by MULAI.cmd). Works in Windows PowerShell 5.1.
# 1) installs the tools you choose with winget  2) GitHub login  3) if this folder came from "Download ZIP",
# creates YOUR repository from the template and clones it  4) runs bones.ps1 init.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = (Resolve-Path (Join-Path $Here '..\..')).Path
$LogDir = Join-Path $Root 'logs'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
try { Start-Transcript -Path (Join-Path $LogDir 'setup_log.txt') -Append | Out-Null } catch { }

function Say([string]$m, [string]$c = 'Gray') { Write-Host $m -ForegroundColor $c }
function Ask([string]$q, [string]$def = 'y') {
    $a = Read-Host "$q [$def]"
    if ([string]::IsNullOrWhiteSpace($a)) { $a = $def }
    return ($a -match '^[yY]')
}
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Has([string]$exe) { return [bool](Get-Command $exe -ErrorAction SilentlyContinue) }
function Winget-Install([string]$id, [string]$label) {
    Say "  installing $label ($id) ..." 'Cyan'
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
    Refresh-Path
}

Say '=== obsidian-bones setup ===' 'Green'
Say 'Every step asks first. Windows may ask "Do you want to allow this app to make changes?" -> click Yes.'

if (-not (Has 'winget')) {
    Say 'winget (App Installer) is missing. Open Microsoft Store, search "App Installer", click Get/Update, then run MULAI.cmd again.' 'Yellow'
    Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1'
    Read-Host 'Press Enter to close'; exit 1
}

Say ''; Say 'Budget tier? 1 = Zero ($0)   2 = Normal (~$20/month)   3 = Magnum (~$220+/month)   (details: bones/tiers.md)'
$tier = Read-Host 'Choose 1, 2 or 3 [1]'
if ($tier -notmatch '^[123]$') { $tier = '1' }

$base = @(
    @{ Id = 'Git.Git'; Exe = 'git'; Label = 'Git' },
    @{ Id = 'GitHub.cli'; Exe = 'gh'; Label = 'GitHub CLI' },
    @{ Id = 'Microsoft.PowerShell'; Exe = 'pwsh'; Label = 'PowerShell 7' },
    @{ Id = 'astral-sh.uv'; Exe = 'uv'; Label = 'uv (runs Python MCP servers)' },
    @{ Id = 'OpenJS.NodeJS.LTS'; Exe = 'node'; Label = 'Node.js LTS (needed for Gemini CLI and some MCP)' },
    @{ Id = 'GodotEngine.GodotEngine'; Exe = 'godot'; Label = 'Godot 4.8' }
)
foreach ($t in $base) {
    if (Has $t.Exe) { Say "  [ok] $($t.Label) already installed" 'Green'; continue }
    if (Ask "Install $($t.Label)? (y/n)") { Winget-Install $t.Id $t.Label }
}

Say "`nAI tools (install only what you will use; see bones/tiers.md):"
if (-not (Has 'gemini') -and (Ask 'Gemini CLI - free with a Google account (Zero tier). Install? (y/n)')) {
    if (Has 'npm') { npm install -g '@google/gemini-cli' | Out-Host; Refresh-Path } else { Say '  npm missing: install Node.js first, then run MULAI.cmd again' 'Yellow' }
}
if (-not (Has 'copilot') -and (Ask 'GitHub Copilot CLI - Copilot Free plan included (Zero tier). Install? (y/n)')) { Winget-Install 'GitHub.Copilot' 'Copilot CLI' }
$def2 = if ($tier -eq '1') { 'n' } else { 'y' }
if (-not (Has 'claude') -and (Ask 'Claude Code CLI - needs Claude Pro or higher (Normal/Magnum). Install? (y/n)' $def2)) { Winget-Install 'Anthropic.ClaudeCode' 'Claude Code' }
if (Ask 'Claude Desktop app - chat + Claude Code in a window (Normal/Magnum). Install? (y/n)' $def2) { Winget-Install 'Anthropic.Claude' 'Claude Desktop' }
if (-not (Has 'codex') -and (Ask 'Codex CLI - needs ChatGPT Plus or higher (Normal/Magnum). Install? (y/n)' $def2)) { Winget-Install 'OpenAI.Codex' 'Codex CLI' }
if (Ask 'VS Code (editor, optional)? (y/n)' 'n') { Winget-Install 'Microsoft.VisualStudioCode' 'VS Code' }
if (Ask 'Blender (3D, optional)? (y/n)' 'n') { Winget-Install 'BlenderFoundation.Blender' 'Blender' }

Refresh-Path
if (-not (Has 'gh')) { Say 'GitHub CLI is not available yet. Close this window and run MULAI.cmd again.' 'Yellow'; Read-Host 'Enter to close'; exit 1 }

gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    Say "`nGitHub login: a code appears below; your browser opens; paste the code and click Authorize." 'Cyan'
    Say 'No GitHub account yet? Make one first at https://github.com/signup (free).'
    gh auth login --hostname github.com --git-protocol https --web
}

$isRepo = Test-Path (Join-Path $Root '.git')
$work = $Root
if (-not $isRepo) {
    Say "`nThis folder came from Download ZIP. Let's create YOUR game repository from the template." 'Cyan'
    $name = Read-Host 'Name for your game repository (letters, digits, dashes) [my-game]'
    if ([string]::IsNullOrWhiteSpace($name)) { $name = 'my-game' }
    $vis = if (Ask 'Make it private? (recommended until your first public demo) (y/n)') { '--private' } else { '--public' }
    $parent = Split-Path -Parent $Root
    Push-Location $parent
    gh repo create $name --template MRaziqSY/obsidian-bones $vis --clone | Out-Host
    Pop-Location
    $work = Join-Path $parent $name
    if (-not (Test-Path (Join-Path $work '.git'))) { Say 'Could not create or clone the repository. Read logs\setup_log.txt.' 'Red'; Read-Host 'Enter'; exit 1 }
    Say "Your repository is in: $work" 'Green'
}

$ps = if (Has 'pwsh') { 'pwsh' } else { 'powershell' }
Push-Location $work
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $work 'scripts\bones.ps1') init
Pop-Location
Say "`nDone. Open a terminal in $work and start your AI tool there (e.g. gemini), then type: start the interview" 'Green'
try { Stop-Transcript | Out-Null } catch { }
