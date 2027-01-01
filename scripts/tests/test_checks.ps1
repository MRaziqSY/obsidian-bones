# Tests three things that once passed without anybody noticing (kit 0.2.1): an asset without a ledger row, a key inside source
# code, and a merge without an answer from GitHub or of a commit nobody reviewed. And that a second review leaves the main folder alone.
# Works on a copy of the kit with a pretend `gh`, so nothing reaches GitHub. Windows PowerShell 5.1 and PowerShell 7 (CI kit.yml + any PC).
# Usage: test_checks.ps1 [-Work <folder>]
param([string]$Work = '')
$ErrorActionPreference = 'Stop'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
if (-not $Work) { $Work = Join-Path ([IO.Path]::GetTempPath()) 'bones checks' }
if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }
$Kit = Join-Path $Work 'kit'; $Fake = Join-Path $Work 'fake'
New-Item -ItemType Directory -Force -Path $Kit, $Fake | Out-Null
$Shell = (Get-Process -Id $PID).Path
$script:fail = 0
function Test-That([string]$Name, [bool]$Good, [string]$Log = '') {
    if ($Good) { Write-Host "  [ OK ] $Name" -ForegroundColor Green; return }
    Write-Host "  [FAIL] $Name" -ForegroundColor Red; if ($Log) { Write-Host $Log }; $script:fail++
}

Push-Location $Repo
try { $files = @(git ls-files --cached --others --exclude-standard) } finally { Pop-Location }
foreach ($f in $files) {
    $src = Join-Path $Repo $f; if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { continue }
    $dst = Join-Path $Kit $f; New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
    Copy-Item -LiteralPath $src -Destination $dst
}
Push-Location $Kit
try { git init -q; git add -A 2>&1 | Out-Null } catch { Write-Verbose "$_" } finally { Pop-Location }

function Invoke-Kit([string[]]$Words) {
    Push-Location $Kit
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $log = (& $Shell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Kit 'scripts/bones.ps1') @Words 2>&1 | Out-String); $code = $LASTEXITCODE }
    finally { $ErrorActionPreference = $prev; Pop-Location }
    return @{ Code = $code; Log = $log }
}
function Set-Text([string]$Path, [string]$Text) {
    $full = Join-Path $Kit $Path; New-Item -ItemType Directory -Force -Path (Split-Path -Parent $full) | Out-Null
    [IO.File]::WriteAllText($full, $Text, (New-Object Text.UTF8Encoding($false)))
}
function Remove-Text([string]$Path) { $full = Join-Path $Kit $Path; if (Test-Path $full) { Remove-Item -Force $full } }

$r = Invoke-Kit @('check')
Test-That 'the kit itself passes' ($r.Code -eq 0 -and $r.Log -match 'RESULT: PASS') $r.Log

# 1) ledger: one row must not excuse another file
$ledger = [IO.File]::ReadAllText((Join-Path $Kit 'assets/LEDGER.csv'))
$head = ($ledger -split "`r?`n")[0]
$cells = @($head -split ',' | ForEach-Object { if ($_.Trim('"') -eq 'path') { 'assets/listed.png' } else { 'x' } })
Set-Text 'assets/LEDGER.csv' ($head + "`n" + ($cells -join ',') + "`n")
Set-Text 'assets/listed.png' 'a'
$r = Invoke-Kit @('check')
Test-That 'an asset with a row passes' ($r.Code -eq 0) $r.Log
Set-Text 'assets/forgotten.png' 'b'
$r = Invoke-Kit @('check')
Test-That 'an asset without a row fails next to one with a row' ($r.Code -ne 0 -and $r.Log -match 'without ledger row: assets/forgotten\.png') $r.Log
Remove-Text 'assets/forgotten.png'; Remove-Text 'assets/listed.png'; Set-Text 'assets/LEDGER.csv' $ledger

# 2) secrets in source code. Keys, numbers and addresses are put together here, so this file does not hold one.
$key = 'ghp_' + ('a1B2' * 9)
foreach ($e in 'luau', 'lua', 'py', 'sh', 'js', 'html', 'cs', 'md') {
    Set-Text "src/secret.$e" "x = '$key'"
    $r = Invoke-Kit @('check')
    Test-That "a key in .$e is found" ($r.Code -ne 0 -and $r.Log -match "src/secret\.$e : api-key") $r.Log
    Remove-Text "src/secret.$e"
}
Set-Text '.env' "KEY=$key"; Push-Location $Kit; git add -f .env; Pop-Location
$r = Invoke-Kit @('check')
Test-That 'a key in .env is found' ($r.Code -ne 0 -and $r.Log -match '\.env : api-key') $r.Log
Push-Location $Kit; git rm -q --cached .env; Pop-Location; Remove-Text '.env'
Set-Text 'src/plain.luau' ("local sound = 'rbxassetid://" + ('12345' * 3) + "'")
Set-Text 'src/plain.py' ('turned = m' + '@' + 'Matrix.Scale(2)  # git' + '@' + 'github.com:someone/game.git')
Set-Text 'game/addons/library/library.cs' ('// made by someone' + '@' + 'library.com')
$r = Invoke-Kit @('check')
Test-That 'asset ids, matrix products and the names in a library are no alarm' ($r.Code -eq 0) $r.Log
Set-Text 'src/plain.py' ('mail = "first.last' + '@' + 'school.edu"')
$r = Invoke-Kit @('check')
Test-That 'an e-mail address in our own code is found' ($r.Code -ne 0 -and $r.Log -match 'src/plain\.py : e-mail') $r.Log
foreach ($f in 'src/plain.luau', 'src/plain.py', 'game/addons/library/library.cs') { Remove-Text $f }
$name = 'Zor' + 'blax'; $short = 'Za' + 'n'; $env:PRIVACY_WORDS = "$name, $short"
try {
    Set-Text 'src/plain.luau' ("local $short" + 'imation = 1')
    $r = Invoke-Kit @('check')
    Test-That 'a private word inside another word in code is no alarm' ($r.Code -eq 0) $r.Log
    Set-Text 'src/plain.luau' ('-- made by ' + $name.ToLower())
    $r = Invoke-Kit @('check')
    Test-That 'a private word in code is found' ($r.Code -ne 0 -and $r.Log -match 'src/plain\.luau : forbidden word') $r.Log
} finally { Remove-Item env:PRIVACY_WORDS; Remove-Text 'src/plain.luau' }

# 3) merge. The pretend gh writes down what it was asked and answers from files.
[IO.File]::WriteAllText((Join-Path $Fake 'gh.ps1'), @'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Add-Content -Path (Join-Path $here 'asked.txt') -Value ($args -join ' ')
if (Test-Path (Join-Path $here 'offline.txt')) { [Console]::Error.WriteLine('error connecting to api.github.com'); exit 1 }
if ($args[0] -eq 'pr' -and $args[1] -eq 'view') { Get-Content -Raw (Join-Path $here 'view.json'); exit 0 }
if ($args[0] -eq 'pr' -and $args[1] -eq 'checks') { 'pass'; exit 0 }
exit 0
'@)
$a = 'a' * 40; $b = 'b' * 40
function Set-Pr([string]$State, [string]$Commit) {
    [IO.File]::WriteAllText((Join-Path $Fake 'view.json'), "{`"state`":`"$State`",`"headRefName`":`"issue-7-x`",`"headRefOid`":`"$Commit`",`"url`":`"https://example.com/7`",`"title`":`"x`"}")
}
function Get-Asked { $p = Join-Path $Fake 'asked.txt'; if (Test-Path $p) { return [IO.File]::ReadAllText($p) }; return '' }
function Clear-Asked { $p = Join-Path $Fake 'asked.txt'; if (Test-Path $p) { Remove-Item -Force $p } }
$oldPath = $env:PATH; $env:PATH = $Fake + [IO.Path]::PathSeparator + $env:PATH
try {
    Set-Pr 'OPEN' $a
    Set-Text 'logs/review-7.md' 'looks good'; Set-Text 'logs/review-7.sha' $a
    Set-Content -Path (Join-Path $Fake 'offline.txt') -Value '1'
    $r = Invoke-Kit @('merge', '7')
    Test-That 'no answer from GitHub stops the merge with an error' ($r.Code -ne 0 -and $r.Log -match 'did not answer' -and (Get-Asked) -notmatch 'pr merge') $r.Log
    Remove-Item -Force (Join-Path $Fake 'offline.txt'); Clear-Asked

    Set-Pr 'OPEN' $b
    $r = Invoke-Kit @('merge', '7')
    Test-That 'a commit pushed after the review is not merged' ($r.Code -ne 0 -and $r.Log -match 'changed after its review' -and (Get-Asked) -notmatch 'pr merge') $r.Log
    Clear-Asked

    Set-Pr 'OPEN' $a
    $r = Invoke-Kit @('merge', '7')
    Test-That 'the reviewed commit is merged, and only that one' ($r.Code -eq 0 -and (Get-Asked) -match "pr merge 7 --merge --delete-branch --match-head-commit $a") ($r.Log + (Get-Asked))
    Test-That 'the review was posted first' ((Get-Asked) -match 'pr review 7 --comment') (Get-Asked)
    Clear-Asked

    Set-Pr 'MERGED' $a
    $r = Invoke-Kit @('merge', '7')
    Test-That 'a PR that is already merged only gets cleaned up' ($r.Code -eq 0 -and (Get-Asked) -notmatch 'pr merge') $r.Log

    # 4) review again after a new commit: its own folder follows, the main folder is left alone even if that one was deleted by hand
    $me = @('-c', 'user.name=t', '-c', 'user.email=t@example.com', '-c', 'core.autocrlf=false')
    $remote = Join-Path $Work 'remote.git'; $folder = Join-Path $Work 'kit-wt/pr-7'
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    Push-Location $Kit
    git init -q --bare $remote 2>$null; git remote add origin $remote 2>$null
    git checkout -q -b main 2>$null; git @me add -A 2>$null; git @me commit -q -m one 2>$null; git push -q origin main 2>$null
    git checkout -q -b issue-7-x 2>$null
    foreach ($i in 1, 2) {
        Add-Content -Path 'README.md' -Value "line $i"; git @me commit -q -a -m "change $i" 2>$null
        git push -q origin HEAD:refs/pull/7/head 2>$null; Set-Variable "c$i" ((git rev-parse HEAD) | Out-String).Trim()
    }
    git checkout -q main 2>$null; git push -q origin "+${c1}:refs/pull/7/head" 2>$null
    Pop-Location
    [IO.File]::WriteAllText((Join-Path $Fake 'codex.ps1'), "if (`$args[0] -eq 'login') { exit 0 }`n`$input | Out-Null`n'Approve. ' + ('Everything shown was checked. ' * 9)`nexit 0`n")
    Set-Pr 'OPEN' $c1; $r = Invoke-Kit @('review', '7', '--model', 'codex')
    Test-That 'the review remembers its commit' ($r.Code -eq 0 -and [IO.File]::ReadAllText((Join-Path $Kit 'logs/review-7.sha')).Trim() -eq $c1) $r.Log
    Push-Location $Kit; git push -q origin "+${c2}:refs/pull/7/head" 2>$null; Pop-Location
    Set-Pr 'OPEN' $c2; $r = Invoke-Kit @('review', '7', '--model', 'codex')
    Test-That 'the review folder follows to the new commit' ($r.Code -eq 0 -and ((git -C $folder rev-parse HEAD) | Out-String).Trim() -eq $c2) $r.Log
    Remove-Item -Recurse -Force $folder; Add-Content -Path (Join-Path $Kit 'LICENSE') -Value 'unsaved work'
    $r = Invoke-Kit @('review', '7', '--model', 'codex')
    $now = ((git -C $Kit branch --show-current) | Out-String).Trim()
    Test-That 'a review folder deleted by hand does not touch unsaved work in the main folder' ($r.Code -eq 0 -and $now -eq 'main' -and [IO.File]::ReadAllText((Join-Path $Kit 'LICENSE')) -match 'unsaved work') $r.Log
    $ErrorActionPreference = $prev
} finally { $env:PATH = $oldPath }

Remove-Item -Recurse -Force $Work -ErrorAction SilentlyContinue
if ($script:fail) { Write-Host "RESULT: $($script:fail) FAILED" -ForegroundColor Red; exit 1 }
Write-Host 'RESULT: PASS' -ForegroundColor Green
