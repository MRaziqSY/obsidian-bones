# Tests the one-file starter bones/setup/obsidian-bones-setup.cmd like a new user would run it (CI kit.yml + any PC).
# Three runs, each a double-click equivalent (cmd /c) that downloads (or copies) the kit, extracts it and runs MULAI as a simulation:
#   1) from a Downloads folder, fresh  2) from a folder with spaces, into a kit home with spaces  3) over an OLD kit (logs kept)
# Usage: test_single_file.ps1 [-Work <folder>] [-Network]   (-Network = really download the latest release instead of a local zip)
param([string]$Work = '', [switch]$Network)
$ErrorActionPreference = 'Stop'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not $Work) { $Work = Join-Path ([IO.Path]::GetTempPath()) 'bones single file' }
if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }
New-Item -ItemType Directory -Force -Path $Work | Out-Null
$fail = 0
function Ok([string]$m) { Write-Host "  [ OK ] $m" -ForegroundColor Green }
function Bad([string]$m) { Write-Host "  [FAIL] $m" -ForegroundColor Red; $script:fail++ }

# the kit as GitHub serves it: a zip with one top folder (built from the working tree, so uncommitted changes are tested too)
$zip = Join-Path $Work 'kit-local.zip'
if (-not $Network) {
    $stage = Join-Path $Work 'zipsrc\obsidian-bones-local'
    New-Item -ItemType Directory -Force -Path $stage | Out-Null
    Push-Location $Repo
    try { $files = @(git ls-files --cached --others --exclude-standard) } finally { Pop-Location }
    foreach ($f in $files) {
        $src = Join-Path $Repo $f; if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { continue }
        $dst = Join-Path $stage $f; New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
        Copy-Item -LiteralPath $src -Destination $dst
    }
    Compress-Archive -Path (Join-Path $Work 'zipsrc\*') -DestinationPath $zip
}
$ver = (Get-Content -Raw (Join-Path $Repo 'bones\KIT_VERSION')).Trim()
$answers = Join-Path $Repo 'scripts\tests\setup_answers_roblox.txt'

function Invoke-Starter([string]$From, [string]$KitHome, [string]$Out) {
    New-Item -ItemType Directory -Force -Path $From | Out-Null
    $cmd = Join-Path $From 'obsidian-bones-setup.cmd'
    Copy-Item -LiteralPath (Join-Path $Repo 'bones\setup\obsidian-bones-setup.cmd') -Destination $cmd
    $env:BONES_TEST = '1'; $env:BONES_LANG = 'id'; $env:BONES_HOME = $KitHome
    $env:BONES_SIMULATE = 'all'; $env:BONES_ANSWERS = $answers; $env:BONES_OUTDIR = $Out
    if ($Network) { $env:BONES_ZIP = '' } else { $env:BONES_ZIP = $zip }
    Push-Location $From
    try { $log = (& cmd.exe /c "`"$cmd`"" 2>&1 | Out-String); $code = $LASTEXITCODE } finally { Pop-Location }
    foreach ($v in 'BONES_TEST', 'BONES_LANG', 'BONES_HOME', 'BONES_SIMULATE', 'BONES_ANSWERS', 'BONES_OUTDIR', 'BONES_ZIP') { Remove-Item "env:$v" -ErrorAction SilentlyContinue }
    return @{ Code = $code; Log = $log }
}
function Test-Run($r, [string]$KitHome, [string]$Out, [string]$Name) {
    if ($r.Code -ne 0) { Bad "$Name exit $($r.Code)"; Write-Host ($r.Log.Substring([Math]::Max(0, $r.Log.Length - 2500))); return }
    if (-not (Test-Path (Join-Path $KitHome 'bones\setup\setup.ps1'))) { Bad "$Name kit not extracted to $KitHome"; return }
    $kv = (Get-Content -Raw (Join-Path $KitHome 'bones\KIT_VERSION')).Trim()
    if (-not $Network -and $kv -ne $ver) { Bad "$Name kit version $kv, expected $ver"; return }
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Repo 'scripts\tests\verify_setup_sim.ps1') $Out 'id-roblox' | Out-Host
    if ($LASTEXITCODE) { Bad "$Name MULAI simulation profile wrong"; return }
    Ok "$Name (kit $kv in '$KitHome')"
}

# 1) Downloads folder, fresh kit home
$h1 = Join-Path $Work 'home1\obsidian-bones'; $o1 = Join-Path $Work 'out1'
$r = Invoke-Starter (Join-Path $Work 'Users\Tester\Downloads') $h1 $o1
Test-Run $r $h1 $o1 'from Downloads, fresh'

# 2) folder with spaces, kit home with spaces
$h2 = Join-Path $Work 'First Last\obsidian bones'; $o2 = Join-Path $Work 'out 2'
$r = Invoke-Starter (Join-Path $Work 'First Last\My Downloads') $h2 $o2
Test-Run $r $h2 $o2 'from a folder with spaces'

# 3) an OLD kit is already there (v0.1.5 with saved answers): replaced, answers kept, old copy in <home>.old
$h3 = Join-Path $Work 'home3\obsidian-bones'; $o3 = Join-Path $Work 'out3'
New-Item -ItemType Directory -Force -Path (Join-Path $h3 'bones'), (Join-Path $h3 'logs') | Out-Null
Set-Content -Path (Join-Path $h3 'bones\KIT_VERSION') -Value '0.1.5' -Encoding ASCII
Set-Content -Path (Join-Path $h3 'logs\interview.json') -Value '{"next":3,"answers":{"name":"Lama"}}' -Encoding ASCII
Set-Content -Path (Join-Path $h3 'old-only.txt') -Value 'old' -Encoding ASCII
$r = Invoke-Starter (Join-Path $Work 'Downloads3') $h3 $o3
Test-Run $r $h3 $o3 'over an old kit'
if ($r.Log -notmatch '0\.1\.5 -> ') { Bad 'old kit: no "0.1.5 -> new" message' }
if (-not (Test-Path (Join-Path $h3 'logs\interview.json'))) { Bad 'old kit: logs\interview.json lost' }
if (Test-Path (Join-Path $h3 'old-only.txt')) { Bad 'old kit: stale file left in the new kit' }
if (-not (Test-Path ($h3 + '.old\old-only.txt'))) { Bad 'old kit: no backup in <home>.old' } else { Ok 'old kit kept as <home>.old, answers (logs) carried over' }

# 4) a GAME project with the same folder name is never overwritten
$h4 = Join-Path $Work 'home4\obsidian-bones'; $o4 = Join-Path $Work 'out4'
New-Item -ItemType Directory -Force -Path (Join-Path $h4 'bones') | Out-Null
Set-Content -Path (Join-Path $h4 'bones\profile.yaml') -Value 'stage: 2' -Encoding ASCII
$r = Invoke-Starter (Join-Path $Work 'Downloads4') $h4 $o4
if ((Get-Content -Raw (Join-Path $h4 'bones\profile.yaml')).Trim() -ne 'stage: 2' -or (Test-Path (Join-Path $h4 'bones\setup'))) { Bad 'a game folder named like the kit home was changed' }
elseif (-not (Test-Path ($h4 + '-kit\bones\setup\setup.ps1'))) { Bad 'kit not placed next to the game folder (<home>-kit)' }
else { Ok 'a game folder with the same name is left alone (kit went to <home>-kit)' }

if ($fail -gt 0) { Write-Host "SINGLE-FILE TEST: $fail failure(s)" -ForegroundColor Red; exit 1 }
Write-Host 'SINGLE-FILE TEST: PASS' -ForegroundColor Green
