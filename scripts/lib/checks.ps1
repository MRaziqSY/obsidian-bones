# Deterministic checks run locally (`bones.ps1 check`) and in CI (ci.yml). Mechanical rules live here, not in AGENTS.md (R8).

# -Code adds source code to the documents and data that every check reads.
function Get-RepoTextFiles([switch]$Code) {
    $R = $script:Root
    $files = @()
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git -and (Test-Path (Join-Path $R '.git'))) {
        Push-Location $R
        $files = @(git ls-files --cached --others --exclude-standard 2>$null)
        Pop-Location
    } else {
        $files = @(Get-ChildItem -Recurse -File $R | ForEach-Object { $_.FullName.Substring($R.Length + 1) -replace '\\', '/' })
    }
    $ext = '\.(md|ya?ml|gd|tscn|tres|cfg|godot|csv|json|toml|ps1|cmd|txt|gitignore|gitattributes)$|^LICENSE$|^CLAUDE\.md$'
    if ($Code) { $ext += '|\.(luau|lua|py|sh|js|mjs|cjs|ts|jsx|tsx|html|css|cs|gdshader|ini|env|xml|bat)$|(^|/)\.env[^/]*$' }
    return @($files | Where-Object { $_ -match $ext -and (Test-Path (Join-Path $R $_)) })
}

function Test-AgentsFile {
    $p = Join-Path $script:Root 'AGENTS.md'
    $size = (Get-Item $p).Length
    $ok = $true
    if ($size -le 6144) { Write-Ok "AGENTS.md size $size bytes (limit 6144)" } else { Write-Bad "AGENTS.md is $size bytes, limit 6144 (W1)"; $ok = $false }
    $rows = @((Read-Utf8File $p) -split "`n" | Where-Object { $_ -match '^\|\s*R\d+\s*\|' })
    $bad = @($rows | Where-Object { $_ -notmatch '\|\s*\d{4}-\d{2}-\d{2}\s*\|\s*$' })
    if ($rows.Count -gt 0 -and $bad.Count -eq 0) { Write-Ok "$($rows.Count) rules, each with a review-by date" } else { Write-Bad "rules without a review-by date: $($bad.Count)"; $ok = $false }
    return $ok
}

function Get-ExpiredRules {
    $today = (Get-Date).ToString('yyyy-MM-dd')
    $rows = @((Read-Utf8File (Join-Path $script:Root 'AGENTS.md')) -split "`n" | Where-Object { $_ -match '^\|\s*(R\d+)\s*\|.*\|\s*(\d{4}-\d{2}-\d{2})\s*\|\s*$' })
    $out = @()
    foreach ($r in $rows) { if ($r -match '^\|\s*(R\d+)\s*\|.*\|\s*(\d{4}-\d{2}-\d{2})\s*\|\s*$') { if ($Matches[2] -lt $today) { $out += "$($Matches[1]) (review-by $($Matches[2]))" } } }
    return $out
}

function Test-LessonsCounters {
    $text = Read-Utf8File (Join-Path $script:Root 'bones/LESSONS.md')
    $ok = $true; $n = 0
    foreach ($line in ($text -split "`n" | Where-Object { $_ -match '^\|\s*W\d+' })) {
        $cells = $line -split '\|'
        $counter = $cells[$cells.Count - 2]
        foreach ($m in [regex]::Matches($counter, '`([^`]+)`')) {
            $path = $m.Groups[1].Value
            if ($path -notmatch '[/\\]' -and $path -notmatch '\.(md|ya?ml|csv|ps1|gd)$') { continue }
            $n++
            if (-not (Test-Path (Join-Path $script:Root $path))) { Write-Bad "LESSONS counter missing: $path ($($cells[1].Trim()))"; $ok = $false }
        }
    }
    if ($ok) { Write-Ok "LESSONS: all $n counter files exist (W1-W16)" }
    return $ok
}

function Test-SkillsInSync {
    $src = Join-Path $script:Root 'bones/skills'
    $ok = $true
    foreach ($d in Get-ChildItem -Directory $src) {
        $a = Read-Utf8File (Join-Path $d.FullName 'SKILL.md')
        foreach ($t in @('.agents/skills', '.claude/skills')) {
            $p = Join-Path $script:Root "$t/$($d.Name)/SKILL.md"
            if (-not (Test-Path $p) -or ((Read-Utf8File $p) -ne $a)) { Write-Bad "skill $($d.Name) out of sync in $t (run: bones.ps1 sync)"; $ok = $false }
        }
    }
    if ($ok) { Write-Ok "skills in sync (.agents/skills, .claude/skills)" }
    return $ok
}

function Test-Ledger {
    $R = $script:Root
    $ledger = Join-Path $R 'assets/LEDGER.csv'
    $rows = @(Import-Csv $ledger)
    $known = @{}; foreach ($row in $rows) { $known[($row.path -replace '\\', '/')] = $true }
    $missing = @()
    foreach ($assetDir in @((Join-Path $R 'game/assets'), (Join-Path $R 'assets'))) {   # Godot assets, and source files of Roblox assets
        if (-not (Test-Path $assetDir)) { continue }
        foreach ($f in Get-ChildItem -Recurse -File $assetDir | Where-Object { $_.Extension -notin @('.import', '.uid', '.md') -and $_.Name -ne 'LEDGER.csv' }) {
            $rel = $f.FullName.Substring($R.Length + 1) -replace '\\', '/'
            if (-not $known.ContainsKey($rel)) { $missing += $rel }
        }
    }
    if ($missing.Count -eq 0) { Write-Ok "asset ledger covers every file in game/assets and assets/ ($($rows.Count) rows)"; return $true }
    foreach ($m in $missing) { Write-Bad "asset without ledger row: $m (R3)" }
    return $false
}

function Test-Encoding {
    $R = $script:Root
    $enc = New-Object Text.UTF8Encoding($false, $true)
    $bad = @()
    $moji = [string][char]0x00C3 + '|' + [string][char]0x00E2 + [char]0x20AC
    foreach ($f in Get-RepoTextFiles) {
        $bytes = [IO.File]::ReadAllBytes((Join-Path $R $f))
        try { $t = $enc.GetString($bytes) } catch { $bad += "$f (not UTF-8)"; continue }
        if ($t -match $moji) { $bad += "$f (double-encoded text)" }
    }
    if ($bad.Count -eq 0) { Write-Ok "encoding: all text files are clean UTF-8 (W10)"; return $true }
    foreach ($b in $bad) { Write-Bad "encoding: $b" }
    return $false
}

function Test-Privacy {
    $R = $script:Root
    $words = @()
    $loc = Get-LocalProfile
    if ($loc -and $loc.forbidden_words) { $words += @($loc.forbidden_words) }
    if ($env:PRIVACY_WORDS) { $words += @($env:PRIVACY_WORDS -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
    $allow = @()
    $allowFile = Join-Path $R 'bones/privacy-allow.txt'
    if (Test-Path $allowFile) { $allow = @((Read-Utf8File $allowFile) -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) }
    $patterns = @{
        'e-mail'   = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
        'id-number'= '(?<![\d.])\d{12,}(?![\d.])'
        'api-key'  = '(sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{20,}|AIza[0-9A-Za-z_-]{30,}|xox[bp]-[A-Za-z0-9-]{10,})'
    }
    # Code is scanned too. Long numbers there are mostly public asset and place ids, and libraries name their authors by e-mail.
    $plain = @{}; foreach ($f in Get-RepoTextFiles) { $plain[$f] = $true }
    $library = '(^|/)(addons|node_modules|vendor|Packages|ServerPackages|DevPackages)/'
    $hits = @()
    foreach ($f in Get-RepoTextFiles -Code) {
        if ($f -eq 'bones/profile.local.yaml' -or $f -eq 'bones/privacy-allow.txt') { continue }
        $t = Read-Utf8File (Join-Path $R $f)
        foreach ($k in $patterns.Keys) {
            if (-not $plain[$f] -and ($k -eq 'id-number' -or ($k -eq 'e-mail' -and $f -match $library))) { continue }
            foreach ($m in [regex]::Matches($t, $patterns[$k])) {
                $v = $m.Value
                if ($k -eq 'e-mail' -and ($v -match '(noreply|example\.(com|org)|users\.noreply\.github\.com)')) { continue }
                # in code `a@b.c` can be a matrix product or a Git address
                if ($k -eq 'e-mail' -and -not $plain[$f] -and ($v -like 'git@*' -or $v -cnotmatch '@[a-z0-9.-]+\.(com|net|org|edu|gov|io|dev|me|id|co|uk|de|fr|gg|app|xyz|info)$')) { continue }
                if ($allow -contains $v) { continue }
                $hits += "$f : $k"
            }
        }
        if (-not $plain[$f] -and $f -match $library) { continue }
        # In code only as a whole word, or a short name would be found inside ordinary words (Ani in Animation).
        foreach ($w in $words) {
            $found = if ($plain[$f]) { $t.IndexOf([string]$w, [StringComparison]::OrdinalIgnoreCase) -ge 0 } else { $t -match ('(?<![\p{L}\p{N}])' + [regex]::Escape([string]$w) + '(?![\p{L}\p{N}])') }
            if ($found) { $hits += "$f : forbidden word" }
        }
    }
    $hits = @($hits | Select-Object -Unique)
    if ($hits.Count -eq 0) { Write-Ok "privacy scan clean ($($words.Count) private words + patterns) (R5)"; return $true }
    foreach ($h in $hits) { Write-Bad "privacy: $h" }
    return $false
}

function Test-Vendors {
    $R = $script:Root
    try { $v = (Read-Utf8File (Join-Path $R 'bones/vendors.json')) | ConvertFrom-Json } catch { Write-Bad "bones/vendors.json is not valid JSON: $($_.Exception.Message)"; return $false }
    $ok = $true
    $tools = @($v.tools.PSObject.Properties.Name)
    foreach ($k in @($v.base) + @($v.optional)) { if ($tools -notcontains $k) { Write-Bad "vendors.json: base/optional tool '$k' is not in tools"; $ok = $false } }
    foreach ($p in $v.subscriptions.PSObject.Properties) {
        foreach ($k in @($p.Value.main, $p.Value.reviewer, $p.Value.app)) {
            if ($tools -notcontains $k) { Write-Bad "vendors.json: subscription '$($p.Name)' uses unknown tool '$k'"; $ok = $false }
            if ($v.deprecated.$k) { Write-Bad "vendors.json: subscription '$($p.Name)' uses deprecated tool '$k'"; $ok = $false }
        }
    }
    foreach ($e in $v.engines.PSObject.Properties) { foreach ($k in @($e.Value.tools)) { if ($tools -notcontains $k) { Write-Bad "vendors.json: engine '$($e.Name)' uses unknown tool '$k'"; $ok = $false } } }
    if (-not $v.engines.godot) { Write-Bad "vendors.json: engine 'godot' (the default) is missing"; $ok = $false }
    foreach ($m in @($v.tiers.magnum.models)) { if ($tools -notcontains $m) { Write-Bad "vendors.json: magnum model '$m' unknown"; $ok = $false } }
    foreach ($p in $v.tools.PSObject.Properties) {
        $t = $p.Value
        if (-not $t.label -or -not $t.url -or -not $t.manual.id -or -not $t.manual.en) { Write-Bad "vendors.json: tool '$($p.Name)' needs label, url, manual.id and manual.en"; $ok = $false }
        if ($t.ai -and (-not $t.headless -or -not $t.review -or -not $t.vendor)) { Write-Bad "vendors.json: AI tool '$($p.Name)' needs vendor, headless and review"; $ok = $false }
    }
    $checked = [datetime]::ParseExact([string]$v.checked, 'yyyy-MM-dd', $null)
    $age = ((Get-Date) - $checked).Days
    if ($ok) { Write-Ok "vendors.json: $($tools.Count) tools, $(@($v.subscriptions.PSObject.Properties).Count) subscriptions, checked $age days ago" }
    if ($age -gt 60) { Write-Warn2 "vendors.json checked $age days ago -> re-check the official pages (vendor-watch workflow)" }
    return $ok
}

function Test-KitFiles {
    $R = $script:Root
    $ok = $true; $n = 0
    foreach ($l in ((Read-Utf8File (Join-Path $R 'bones/kit_files.txt')) -split "`n")) {
        $l = $l.Trim(); if (-not $l -or $l.StartsWith('#')) { continue }
        $n++
        if (-not (Test-Path (Join-Path $R $l))) { Write-Bad "kit_files.txt lists a missing path: $l"; $ok = $false }
    }
    $ver = (Read-Utf8File (Join-Path $R 'bones/KIT_VERSION')).Trim()
    if ($ver -notmatch '^\d+\.\d+\.\d+$') { Write-Bad "bones/KIT_VERSION must look like 1.2.3 (is '$ver')"; $ok = $false }
    $ex = Get-BonesYaml 'bones/profile.example.yaml'
    if ([string]$ex.kit_version -ne $ver) { Write-Bad "bones/profile.example.yaml kit_version is '$($ex.kit_version)', KIT_VERSION is '$ver'"; $ok = $false }
    if ($ok) { Write-Ok "kit files: $n paths present, kit version $ver" }
    return $ok
}

# Loop first (bones/STAGES.md): before the Loop gate (stage < 3) no open Issue may carry the label `system`.
# A warning, never a failure: the owner decides. Needs gh (signed in, or GH_TOKEN in CI); silently skipped otherwise.
function Test-LoopGate {
    $R = $script:Root
    if (-not (Test-Path (Join-Path $R 'bones/profile.yaml'))) { return $true }   # the kit itself has no profile
    $p = Get-Profile
    $stage = 0; if ($p.stage) { $stage = [int]$p.stage }
    if ($stage -ge 3) { Write-Ok "Loop gate passed (stage $stage): systems allowed"; return $true }
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $true }
    Push-Location $R
    try { $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; $n = (gh issue list --label system --state open --json number --jq 'length' 2>$null | Out-String).Trim(); $ErrorActionPreference = $prev } finally { Pop-Location }
    if ($n -match '^\d+$' -and [int]$n -gt 0) { Write-Warn2 "$n open Issue(s) labeled 'system' before the Loop gate (stage $stage < 3). Loop first: park them until docs/LOOP.md says 'Gate: PASSED' (skill loop-lab)" }
    elseif ($n -match '^\d+$') { Write-Ok "Loop first: no 'system' Issues before the Loop gate (stage $stage)" }
    return $true
}

function Invoke-AllChecks {
    Write-Host "obsidian-bones check" -ForegroundColor Cyan
    $results = @(
        (Test-AgentsFile), (Test-LessonsCounters), (Test-SkillsInSync), (Test-Ledger), (Test-Encoding), (Test-Privacy), (Test-Vendors), (Test-KitFiles), (Test-LoopGate)
    )
    $budget = Get-BonesYaml 'bones/budgets.yaml'
    if ($budget -and $budget.frame_ms_avg) { Write-Ok "budgets.yaml readable ($($budget.Keys.Count) budgets)" } else { Write-Bad 'budgets.yaml unreadable'; $results += $false }
    if ($results -contains $false) { Write-Host 'RESULT: FAIL' -ForegroundColor Red; return $false }
    Write-Host 'RESULT: PASS' -ForegroundColor Green; return $true
}
