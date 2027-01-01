<#
.SYNOPSIS
  obsidian-bones launcher. Run from the repo root:  pwsh scripts/bones.ps1 <command> [options]

  go [<issue>] [-First]         continue: pull, then open your main AI with "what now?" (LANJUT.cmd / CONTINUE.cmd)
  init                          check tools, create bones/profile.yaml if missing, sync, print next steps
  doctor                        checklist with a fix for every problem
  stage <n>                     switch stage 0-8 and regenerate MCP configs (3+ needs 'Gate: PASSED' in docs/LOOP.md: loop first)
  engine roblox                 turn this project into a Roblox project (engines/roblox/template; MULAI does it when you pick Roblox)
  luau                          Roblox: format check, lint, type check, rojo build, Lune tests (same as CI, on this PC)
  labels                        create the labels system, loop-experiment, later, siap-dikode, low-risk (safe to repeat)
  protect                       require green CI before merging to main, for the owner too (branch rule; private repos need GitHub Pro / Student Pack)
  sync                          copy skills to .agents/skills + .claude/skills, regenerate MCP configs
  task <issue> [--model <cli>]  worktree + branch for one Issue, start the CLI as executor (default: team.main)
  review <pr> [--model <cli>]   waits for CI, then read-only review by another vendor -> logs/review-<pr>.md (-Interactive, -NoWait)
  post-review <pr>              post logs/review-<pr>.md as a PR comment (after the owner said yes)
  merge <pr>                    after the owner's yes: post the review, wait for CI, merge exactly the reviewed commit, clean up
  cleanup                       remove worktrees and local branches of merged or closed PRs
  tier [-NewWindow]             change tier / subscription (runs MULAI in change mode)
  update                        update the kit to the latest release as a pull request (game/ and docs/ untouched)
  status                        stage, Issues, PRs, CI, worktrees
  check                         AGENTS size, LESSONS counters, skills, ledger, encoding, privacy
  bench                         run the benchmark scene and compare with bones/budgets.yaml
  soak [-Minutes 10]            long run, memory trend
  disclosure                    AI-use disclosure text from assets/LEDGER.csv
  play | editor                 run the game / open the editor (Godot window; Roblox: builds the place and opens Studio)
  mode <auto|manual>            switch how the AI works with you (any time, as often as you like)
  ui <app|terminal>             where LANJUT.cmd opens your AI: its desktop app (default) or a terminal window
  CLIs: claude | codex | agy | copilot (bones/vendors.json).  -NewWindow starts the CLI in a new window (use it from inside an AI session);
  -NoLaunch prints the command instead of starting it.
#>
param(
    [Parameter(Position = 0)][string]$Command = 'help',
    [Parameter(Position = 1, ValueFromRemainingArguments = $true)][object[]]$Rest
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib/common.ps1')
. (Join-Path $PSScriptRoot 'lib/mcp.ps1')
. (Join-Path $PSScriptRoot 'lib/checks.ps1')

# ---- argument parsing (accepts --model x, -Model x, -Minutes n, -Yes, -NoLaunch) ----
$Opt = @{ Model = $null; Minutes = 10; Yes = $false; NoLaunch = $false; NewWindow = $false; Number = $null; First = $false; Interactive = $false; Post = $false; NoWait = $false }
$i = 0; $restArr = @($Rest | Where-Object { $null -ne $_ })
while ($i -lt $restArr.Count) {
    $a = [string]$restArr[$i]
    switch -Regex ($a) {
        '^--?model$'    { $Opt.Model = [string]$restArr[$i + 1]; $i++ ; break }
        '^--?minutes$'  { $Opt.Minutes = [int]$restArr[$i + 1]; $i++ ; break }
        '^--?yes$'      { $Opt.Yes = $true; break }
        '^--?nolaunch$' { $Opt.NoLaunch = $true; break }
        '^--?newwindow$' { $Opt.NewWindow = $true; break }
        '^--?first$'    { $Opt.First = $true; break }
        '^--?interactive$' { $Opt.Interactive = $true; break }
        '^--?post$'     { $Opt.Post = $true; break }
        '^--?nowait$'   { $Opt.NoWait = $true; break }
        '^\d+$'         { $Opt.Number = [int]$a; break }
    }
    $i++
}

$Vendors = (Read-Utf8File (Join-Path $script:Root 'bones/vendors.json')) | ConvertFrom-Json
$CLIs = [ordered]@{}
foreach ($p in $Vendors.tools.PSObject.Properties) { if ($p.Value.ai) { $CLIs[$p.Name] = $p.Value } }
$CLIs['gemini'] = $CLIs['agy']
$Apps = [ordered]@{}
foreach ($p in $Vendors.tools.PSObject.Properties) { if ($p.Value.app) { $Apps[$p.Name] = $p.Value } }   # old profiles: Gemini CLI was replaced by Antigravity CLI (see bones/vendors.json deprecated)

function Get-CliExe([string]$Cli) {
    $t = $CLIs[$Cli]
    $c = Get-Command $t.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @($t.paths | Where-Object { $_ })) { $x = [Environment]::ExpandEnvironmentVariables($p); if (Test-Path $x) { return $x } }
    return $null
}

function Get-RepoName { return (Split-Path -Leaf $script:Root) }
function Get-Engine {
    if (Test-Path (Join-Path $script:Root 'bones/profile.yaml')) { $e = [string](Get-Profile).game.engine; if ($e) { return $e } }
    if (Test-Path (Join-Path $script:Root 'default.project.json')) { return 'roblox' }
    return 'godot'
}

function Start-Cli([string]$Cli, [string]$Dir, [string]$Prompt) {
    if (-not $CLIs.Contains($Cli)) { throw "Unknown --model '$Cli'. Use: claude, codex, agy, copilot" }
    $t = $CLIs[$Cli]; $exe = Get-CliExe $Cli
    if (-not $env:GITHUB_TOKEN -and (Get-Command gh -ErrorAction SilentlyContinue)) {
        try { $env:GITHUB_TOKEN = (gh auth token 2>$null) } catch { }
    }
    $Prompt = $Prompt -replace '"', "'"   # Windows PowerShell 5.1 breaks native arguments that contain double quotes
    $promptFile = Join-Path $Dir '.bones-prompt.txt'
    Write-Utf8File $promptFile $Prompt
    if ($Opt.NoLaunch -or -not $exe) {
        if (-not $exe) { Write-Warn2 "$($t.label) is not installed. Run MULAI.cmd (option 3) to install it." }
        Write-Info "Start it yourself:  cd `"$Dir`"  then  $($t.exe)  and paste the text of .bones-prompt.txt"
        return
    }
    # the prompt is passed from the file so quotes and newlines survive Windows PowerShell 5.1
    $pre = ''; if ($t.start -ne 'positional') { $pre = $t.start }
    if ($Opt.NewWindow) {
        $shell = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
        $cmd = "Set-Location -LiteralPath '$Dir'; `$p = Get-Content -Raw -Encoding UTF8 '.bones-prompt.txt'; & '$exe' $pre `$p"
        Start-Process $shell -ArgumentList ('-NoExit -Command ' + (Format-Arg $cmd))
        Write-Ok "$($t.label) started in a new window in $Dir"
        return
    }
    Push-Location $Dir
    try { $p = Get-Content -Raw -Encoding UTF8 $promptFile; if ($pre) { & $exe $pre $p } else { & $exe $p } } finally { Pop-Location }
}

function Get-Slug([string]$t) { $s = ($t.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'); if ($s.Length -gt 40) { $s = $s.Substring(0, 40).Trim('-') }; return $s }

function Invoke-Sync {
    $p = Get-Profile
    $stage = [int]$p.stage
    $extra = @(); if ($p.mcp_extra) { $extra = @($p.mcp_extra) }
    $n = Sync-Skills
    $on = New-McpConfigs $stage $extra
    Write-Ok "skills copied: $n -> .agents/skills, .claude/skills"
    Write-Ok "MCP for stage ${stage}: $(@($on) -join ', ')  (.mcp.json, .agents/mcp_config.json, .codex/config.toml, .vscode/mcp.json)"
}

function Invoke-Doctor {
    Write-Host 'obsidian-bones doctor' -ForegroundColor Cyan
    $fail = 0
    Write-Info ("PowerShell " + $PSVersionTable.PSVersion.ToString() + $(if ($PSVersionTable.PSVersion.Major -lt 7) { '  (works; PowerShell 7 recommended: winget install Microsoft.PowerShell)' } else { '' }))
    $tools = [ordered]@{
        git = @('git', 'winget install Git.Git'); gh = @('gh', 'winget install GitHub.cli'); uv = @('uv', 'winget install astral-sh.uv'); node = @('node', 'winget install OpenJS.NodeJS.LTS')
    }
    foreach ($k in $tools.Keys) {
        $v = Get-ToolVersion $tools[$k][0]
        if ($v) { Write-Ok "$k  $v" } else { Write-Bad "$k missing -> $($tools[$k][1])"; $fail++ }
    }
    $engine = Get-Engine
    if ($engine -eq 'roblox') {
        $rk = Get-Command rokit -ErrorAction SilentlyContinue
        if (-not $rk) { $rkp = Join-Path $env:USERPROFILE '.rokit/bin/rokit.exe'; if (Test-Path $rkp) { $rk = $rkp } }
        if ($rk) { Write-Ok 'rokit (Roblox tools are pinned in rokit.toml; first time: rokit install)' } else { Write-Bad 'rokit missing -> MULAI.cmd, option 3 (or: irm https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | iex)'; $fail++ }
        foreach ($t in @('rojo', 'stylua', 'selene', 'lune')) { if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Write-Warn2 "$t not found -> run: rokit install (in this folder)" } }
        $studio = $null; try { $studio = Get-StartApps -ErrorAction Stop | Where-Object { $_.Name -like 'Roblox Studio*' } | Select-Object -First 1 } catch { }
        if ($studio) { Write-Ok 'Roblox Studio installed (MCP: Assistant -> MCP -> Quick connect)' } else { Write-Warn2 'Roblox Studio not found -> https://create.roblox.com/landing (needed from stage 2: gray-box, playtest)' }
    } else {
        $g = Find-Godot
        if ($g) { $gv = (& $g --version 2>$null | Out-String).Trim(); if ($gv -match '^4\.8') { Write-Ok "godot $gv" } else { Write-Warn2 "godot $gv (template is tested on 4.8)" } }
        else { Write-Bad 'godot missing -> run MULAI.cmd / bones/setup/setup.ps1, or set $env:GODOT to the Godot console exe'; $fail++ }
    }
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        gh auth status *> $null
        if ($LASTEXITCODE -eq 0) { Write-Ok 'gh logged in' } else { Write-Bad 'gh not logged in -> gh auth login'; $fail++ }
    }
    $prof = $null; if (Test-Path (Join-Path $script:Root 'bones/profile.yaml')) { $prof = Get-Profile; Write-Ok "profile.yaml (tier $($prof.tier), stage $($prof.stage))" } else { Write-Warn2 'no bones/profile.yaml yet -> double-click MULAI.cmd / START.cmd' }
    $team = @(); if ($prof -and $prof.team -and $prof.team.models) { $team = @($prof.team.models.Keys) }
    foreach ($k in @('claude', 'codex', 'agy', 'copilot')) {
        $exe = Get-CliExe $k; $need = $team -contains $k
        if (-not $exe) { if ($need) { Write-Bad "$($CLIs[$k].label) missing (your team uses it) -> MULAI.cmd, option 3"; $fail++ }; continue }
        $v = Get-ToolVersion $exe
        if (-not $v) { if ($need) { Write-Bad "$($CLIs[$k].label) missing (your team uses it) -> MULAI.cmd, option 3"; $fail++ }; continue }   # e.g. the VS Code 'copilot' shim
        $st = @($CLIs[$k].status | Where-Object { $_ })
        $login = ''
        if ($need -and $st.Count -gt 0) { & $exe @st *> $null; if ($LASTEXITCODE -eq 0) { $login = ', signed in' } else { $login = ', NOT signed in' } }
        if ($login -eq ', NOT signed in') { Write-Warn2 "AI $k  $v$login -> MULAI.cmd, option 3" } else { Write-Ok "AI $k  $v$login" }
    }
    foreach ($p in $Vendors.deprecated.PSObject.Properties) {
        if ($team -contains $p.Name) { Write-Bad "your profile still uses $($p.Value.label): $($p.Value.why.en) -> MULAI.cmd, option 2 (change tier)"; $fail++ }
    }
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $mail = (git -C $script:Root config user.email 2>$null | Out-String).Trim()
        if (-not $mail) { Write-Warn2 'git e-mail not set -> MULAI.cmd sets your GitHub noreply e-mail' }
        elseif ($mail -notmatch 'noreply') { Write-Warn2 "git e-mail is '$mail' (public in every commit) -> use your GitHub noreply e-mail: MULAI.cmd, option 3" }
        else { Write-Ok 'git e-mail is the private GitHub noreply address' }
    }
    $tiers = Read-Utf8File (Join-Path $script:Root 'bones/tiers.md')
    if ($tiers -match 'price_checked:\s*(\d{4}-\d{2}-\d{2})') {
        $age = ((Get-Date) - [datetime]::ParseExact($Matches[1], 'yyyy-MM-dd', $null)).Days
        if ($age -gt 60) { Write-Warn2 "prices/vendors in bones/tiers.md are $age days old -> run: bones.ps1 update (or ask the AI to re-check the official pages)" } else { Write-Ok "prices checked $age days ago" }
    }
    $exp = @(Get-ExpiredRules)
    if ($exp.Count -gt 0) { Write-Warn2 "rules past review-by: $($exp -join ', ') -> ask the owner: keep, change or delete (I7)" } else { Write-Ok 'no expired rules' }
    if (Get-Command git -ErrorAction SilentlyContinue) {
        Push-Location $script:Root
        try {
            $wt = @(git worktree list --porcelain 2>$null | Where-Object { $_ -like 'worktree *' }).Count - 1
            $commits = [int]((git rev-list --count HEAD 2>$null | Out-String).Trim() -replace '\D', '0')
        } finally { Pop-Location }
        if ($wt -gt 3) { Write-Warn2 "$wt worktrees (old ones stay after merges) -> bones.ps1 cleanup" }
        $gdd = Join-Path $script:Root 'docs/GDD.md'
        if ($prof -and $commits -gt 15 -and (Test-Path $gdd) -and (Get-Item $gdd).Length -lt 600) { Write-Warn2 'docs/GDD.md is still the empty template -> ask the AI (skill advisor) to fill it from the game as it is now' }
    }
    [void](Test-LoopGate)
    if (-not (Test-AgentsFile)) { $fail++ }
    if (-not (Test-SkillsInSync)) { $fail++ }
    if ($fail -eq 0) { Write-Host 'DOCTOR: GREEN' -ForegroundColor Green } else { Write-Host "DOCTOR: $fail problem(s)" -ForegroundColor Red }
    return $fail
}

function Install-GodotMcpAddon {
    $dst = Join-Path $script:Root 'game/addons/godot_mcp'
    if (Test-Path $dst) { Write-Ok 'Godot Editor MCP addon already in game/addons/godot_mcp'; return }
    if (-not $Opt.Yes) {
        $a = Read-Host 'Stage 2 uses the Godot Editor MCP addon (MIT, github.com/hybridindie/godot-mcp). Download it into game/addons now? (y/n)'
        if ($a -notmatch '^[yY]') { Write-Warn2 'skipped; the godot MCP needs the addon to see your scenes'; return }
    }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) 'godot_mcp_addon.zip'
    Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/hybridindie/godot-mcp/releases/latest/download/godot_mcp_addon.zip' -OutFile $tmp
    $x = Join-Path ([IO.Path]::GetTempPath()) 'godot_mcp_addon'
    if (Test-Path $x) { Remove-Item -Recurse -Force $x }
    Expand-Archive -Path $tmp -DestinationPath $x
    $found = Get-ChildItem -Recurse -Directory $x | Where-Object { $_.Name -eq 'godot_mcp' } | Select-Object -First 1
    New-Item -ItemType Directory -Force -Path (Join-Path $script:Root 'game/addons') | Out-Null
    Copy-Item -Recurse $found.FullName $dst
    Write-Ok 'addon installed. Open the project in Godot -> Project Settings -> Plugins -> enable "Godot Editor MCP - Addon".'
}

function Invoke-Stage {
    if ($null -eq $Opt.Number -or $Opt.Number -lt 0 -or $Opt.Number -gt 8) { throw 'Usage: bones.ps1 stage <0-8>' }
    $p = Join-Path $script:Root 'bones/profile.yaml'
    if (-not (Test-Path $p)) { Copy-Item (Join-Path $script:Root 'bones/profile.example.yaml') $p }
    $t = Read-Utf8File $p
    $cur = 0; if ($t -match '(?m)^stage:\s*(\d+)') { $cur = [int]$Matches[1] }
    if ($cur -lt 3 -and $Opt.Number -ge 3) {
        # Loop first: systems (stage 3+) only after the Loop gate is recorded as passed
        $loop = Join-Path $script:Root 'docs/LOOP.md'
        $passed = (Test-Path $loop) -and ((Read-Utf8File $loop) -match '(?im)^\W*Gate:\s*PASSED')
        if (-not $passed -and -not $Opt.Yes) { throw "Loop gate not passed: docs/LOOP.md has no 'Gate: PASSED' line (skill loop-lab, bones/STAGES.md stage 2). The owner may override with: bones.ps1 stage $($Opt.Number) -Yes" }
        if (-not $passed) { Write-Warn2 'Loop gate skipped by the owner (-Yes). Note it in docs/LOOP.md.' }
    }
    $t = [regex]::Replace($t, '(?m)^stage:\s*\d+', "stage: $($Opt.Number)")
    Write-Utf8File $p $t
    Write-Ok "stage set to $($Opt.Number) in bones/profile.yaml"
    if ($Opt.Number -ge 2 -and $Opt.Number -le 5) {
        if ((Get-Engine) -eq 'roblox') { Write-Info 'Roblox Studio MCP: open Studio -> Assistant -> settings -> MCP -> Quick connect (Claude Code, Codex). Keep Open Cloud access on Safe or Balanced.' }
        else { Install-GodotMcpAddon }
    }
    Invoke-Sync
    $stages = Read-Utf8File (Join-Path $script:Root 'bones/STAGES.md')
    $row = ($stages -split "`n" | Where-Object { $_ -match "^\|\s*$($Opt.Number) " }) | Select-Object -First 1
    if ($row) { Write-Info ("Exit gate: " + ($row -split '\|')[2].Trim()) }
}

function New-Worktree([string]$Name, [string]$Branch, [string]$From) {
    $wtRoot = Join-Path (Split-Path -Parent $script:Root) ((Get-RepoName) + '-wt')
    $dir = Join-Path $wtRoot $Name
    if (Test-Path $dir) { Write-Ok "worktree exists: $dir"; return $dir }
    New-Item -ItemType Directory -Force -Path $wtRoot | Out-Null
    Push-Location $script:Root
    try {
        git fetch origin --quiet 2>$null
        $exists = git branch --list $Branch
        if ($exists) { git worktree add $dir $Branch | Out-Null } else { git worktree add -b $Branch $dir $From | Out-Null }
    } finally { Pop-Location }
    Write-Ok "worktree: $dir  (branch $Branch)"
    return $dir
}

function Invoke-Task {
    if (-not $Opt.Number) { throw 'Usage: bones.ps1 task <issue> [--model <claude|codex|agy|copilot>]' }
    if (-not $Opt.Model) { $Opt.Model = Get-TeamCli 'main' }
    $n = $Opt.Number
    $issue = gh issue view $n --json title,body,url | ConvertFrom-Json
    $slug = Get-Slug $issue.title; $branch = "issue-$n"; if ($slug) { $branch += "-$slug" }   # never 'issue-1-' (empty slug)
    $dir = New-Worktree "issue-$n" $branch 'origin/main'
    $prompt = @"
Use the executor skill. You are the EXECUTOR for GitHub Issue #$n ($($issue.url)) in this worktree on branch $branch.
Title: $($issue.title)

$($issue.body)

Rules: read AGENTS.md. Work only in this folder. Test first for logic. Run 'pwsh scripts/bones.ps1 check' before the PR.
Open a PR that closes #$n, fill the template (Done when, author model = $($Opt.Model)), then stop. Never run gh pr merge: after the review the owner says yes and you run bones.ps1 merge.
"@
    Start-Cli $Opt.Model $dir $prompt
}

function Get-TeamCli([string]$Role) {
    $p = Get-Profile
    $v = ''
    if ($p.team) { $v = [string]$p.team.$Role }
    if (-not $v -and $p.team -and $p.team.models) {
        # profiles from kit 0.1.0 have no team.main / team.reviewer: derive them from the roles
        foreach ($k in @($p.team.models.Keys)) {
            $roles = @($p.team.models[$k].roles)
            if ($Role -eq 'main' -and ($roles -contains 'executor' -or $roles -contains 'advisor')) { $v = $k; break }
            if ($Role -eq 'reviewer' -and $roles -contains 'reviewer') { $v = $k; break }
        }
    }
    if (-not $v) { if ($Role -eq 'main') { $v = 'claude' } else { $v = 'agy' } }
    if ($v -eq 'gemini') { $v = 'agy' }
    return $v
}

function Get-ReviewText([string]$Cli, [string]$Dir, [string]$Instr) {
    $t = $CLIs[$Cli]; $exe = Get-CliExe $Cli
    if (-not $exe) { return $null }
    $st = @($t.status | Where-Object { $_ })
    if ($st.Count -gt 0) { & $exe @st *> $null; if ($LASTEXITCODE -ne 0) { Write-Warn2 "$($t.label) is not signed in (MULAI.cmd -> 3)"; return $null } }
    $outFile = Join-Path $script:Root "logs/review-$Cli-answer.md"
    if (Test-Path $outFile) { Remove-Item -Force $outFile }
    $a = @($t.review | ForEach-Object { if ($_ -eq '{prompt}') { $Instr } elseif ($_ -eq '{out}') { $outFile } else { $_ } })
    $errLog = Join-Path $script:Root "logs/review-$Cli-stderr.txt"
    New-Item -ItemType Directory -Force -Path (Split-Path $errLog) | Out-Null
    $prev = $ErrorActionPreference; $prevEnc = $OutputEncoding
    Push-Location $Dir
    try {
        $ErrorActionPreference = 'Continue'
        if ($t.review_stdin) {
            # the whole prompt goes through stdin: no file access needed (Codex's Windows read-only sandbox cannot read the prompt file)
            $OutputEncoding = New-Object Text.UTF8Encoding($false)
            $out = (Read-Utf8File (Join-Path $Dir '.bones-review.md') | & $exe @a 2> $errLog | Out-String)
        } else { $out = (& $exe @a 2> $errLog | Out-String) }
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev; $OutputEncoding = $prevEnc; Pop-Location }
    $err = ''; if (Test-Path $errLog) { $err = Read-Utf8File $errLog }
    if (Test-Path $outFile) { $out = Read-Utf8File $outFile }   # Codex writes its final answer to a file (-o); its progress goes to stderr
    $bad = '(?i)(usage limit|rate limit|quota exceeded|not signed in|not logged in|please run /login|could ?n.t (read|open|access)|access (to the file )?(was )?denied|permission denied)'
    # refusals appear at the start of an answer; the rest may quote code that contains these words (the diff is echoed to stderr too)
    $head = $out.Trim(); if ($head.Length -gt 300) { $head = $head.Substring(0, 300) }
    if ($code -ne 0 -or $out.Trim().Length -lt 200 -or $head -match $bad) { Write-Warn2 "$($t.label) could not review (exit $code; details in logs/review-$Cli-stderr.txt)"; return $null }
    return $out.Trim()
}

# One PR as GitHub knows it. Without an answer (offline, signed out, wrong number) it stops: no answer never counts as "done".
function Get-Pr([int]$Pr, [string]$Fields) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $raw = (gh pr view $Pr --json $Fields 2>$null | Out-String).Trim(); $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prev }
    if ($code -ne 0 -or -not $raw) { throw "GitHub did not answer about PR #$Pr. Nothing was changed. Check the number, the internet and 'gh auth status', then try again." }
    return ($raw | ConvertFrom-Json)
}

function Invoke-Review {
    if (-not $Opt.Number) { throw 'Usage: bones.ps1 review <pr> [--model <claude|codex|agy|copilot>] [-Interactive] [-Post]' }
    $n = $Opt.Number
    $pr = Get-Pr $n 'title,body,url,headRefName,author'
    # pick a reviewer whose vendor differs from the PR author (PR template line "Author model / CLI / vendor: ...")
    $author = ''; if ($pr.body -match '(?im)^\s*-\s*Author model[^:]*:\s*([A-Za-z]+)') { $author = $Matches[1].ToLower() }
    $authorVendor = ''; foreach ($k in $CLIs.Keys) { if ($author -eq $k -or $author -eq [string]$CLIs[$k].vendor) { $authorVendor = [string]$CLIs[$k].vendor } }
    $cands = @(); if ($Opt.Model) { $cands += $Opt.Model }
    $cands += (Get-TeamCli 'reviewer')
    $p = Get-Profile; if ($p.team -and $p.team.models) { $cands += @($p.team.models.Keys) }
    $cands = @($cands | Where-Object { $CLIs.Contains($_) } | Select-Object -Unique)
    $others = @($cands | Where-Object { [string]$CLIs[$_].vendor -ne $authorVendor -and (Get-CliExe $_) })
    $main = Get-TeamCli 'main'
    $others = @($others | Where-Object { $_ -ne $main }) + @($others | Where-Object { $_ -eq $main })
    # The folder of an earlier review moves to the newest commit: git refuses to fetch into a branch that is checked out.
    # Only that folder, never the main one, and without --force: git then stops instead of throwing changes away.
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    git -C $script:Root worktree prune 2>$null   # forget folders that were deleted by hand
    $old = ''
    foreach ($w in @(Get-PrWorktrees "pr-$n" $n)) {
        if ($w.Branch -eq "pr-$n" -and (Test-Path -LiteralPath $w.Path) -and (Resolve-Path -LiteralPath $w.Path).Path -ne $script:Root) { $old = $w.Path }
    }
    if ($old) {
        git -C $old fetch origin "pull/$n/head" --quiet 2>$null; $code = $LASTEXITCODE
        if ($code -eq 0) { git -C $old checkout --quiet -B "pr-$n" FETCH_HEAD 2>$null; $code = $LASTEXITCODE }
    } else { git -C $script:Root fetch origin "pull/$n/head:pr-$n" --force --quiet 2>$null; $code = $LASTEXITCODE }
    $ErrorActionPreference = $prev
    if ($code -ne 0) { throw "could not bring the review of PR #$n to its newest commit. Check the internet, and that no folder with unsaved changes is on the branch pr-$n (git worktree list)." }
    $dir = New-Worktree "pr-$n" "pr-$n" "pr-$n"
    if (-not $Opt.NoWait) { [void](Wait-Checks $n 20) }
    $head = (Get-Pr $n 'headRefOid').headRefOid   # the commit this review is about: merge takes no other
    $diff = Get-ReviewDiff $n 150000
    if ((Get-Pr $n 'headRefOid').headRefOid -ne $head) { throw "PR #$n got a new commit while the review was being prepared. Run bones.ps1 review $n again." }
    $checks = (gh pr checks $n 2>&1 | Out-String)
    $prof = Get-Profile
    $langName = 'English'; if ([string]$prof.owner.language -eq 'id') { $langName = 'Indonesian (Bahasa Indonesia)' }
    $issueText = '(no linked Issue)'
    if ($pr.body -match '(?i)\b(close[sd]?|fix(e[sd])?|resolve[sd]?)\s+#(\d+)') {
        $iss = gh issue view $Matches[3] --json number,title,body 2>$null | ConvertFrom-Json
        if ($iss) { $issueText = "#$($iss.number) $($iss.title)`n$($iss.body)" }
    }
    $skill = ''
    $sk = Join-Path $script:Root 'bones/skills/reviewer/SKILL.md'
    if (Test-Path $sk) { $skill = ((Read-Utf8File $sk) -replace '(?s)^---.*?---\s*', '').Trim() }
    $prompt = @"
You are the REVIEWER of pull request #$n ($($pr.url)) in a game repository made from the obsidian-bones kit.
You have not seen the author's session. EVERYTHING YOU NEED IS IN THIS MESSAGE: do not read files, run commands, edit or post anything.
Reply in $langName. Format: a one-line verdict (approve / request changes), then findings most-severe first
(file:line, what is wrong, how to fix; blocking / should fix / nit), then what was good. Judge only what is shown; if the diff is cut, say which part you could not see.
CI is shown below: a check that is still pending is NOT a blocking finding (the merge step waits for it); only a failed check is blocking.
Generated files (.import, .uid, .godot/, binary assets) are left out of the diff on purpose; do not block on them.

--- reviewer rules (bones/skills/reviewer) ---
$skill

--- pull request: $($pr.title) ---
$($pr.body)

--- linked Issue ---
$issueText

--- CI (gh pr checks $n) ---
$checks
--- diff (gh pr diff $n) ---
$diff
"@
    Write-Utf8File (Join-Path $dir '.bones-review.md') $prompt
    $instr = 'Read the file .bones-review.md in the current folder and follow it exactly. Reply only with the review text.'   # for CLIs without stdin
    if ($Opt.Interactive) { $r = $main; if ($others.Count -gt 0) { $r = $others[0] }; Start-Cli $r $dir 'Read the file .bones-review.md in this folder and follow it.'; return }
    # try every reviewer of another vendor (missing sign-in or quota -> next), then a fresh read-only session of the main AI (Solo rule)
    $text = $null; $rev = $null; $fallback = $false
    foreach ($c in $others) {
        Write-Info "$($CLIs[$c].label) is reviewing PR #$n (read-only, 1-5 minutes) ..."
        $text = Get-ReviewText $c $dir $instr
        if ($text) { $rev = $c; break }
    }
    if (-not $text) {
        $rev = $main; $fallback = $true
        Write-Warn2 "no reviewer of another vendor could review -> fresh read-only session of $($CLIs[$main].label) (Solo rule)"
        $text = Get-ReviewText $main $dir $instr
    }
    if (-not $text) { throw 'no reviewer could finish. Check sign-in / quota: bones.ps1 doctor' }
    $note = ''; if ($fallback) { $note = ' (fallback: same vendor as the author, fresh session)' }
    $body = "**AI review by $($CLIs[$rev].label) - vendor $($CLIs[$rev].vendor)$note**`n_Written by the AI reviewer, posted from the owner's account. Reviewed commit: $head._`n`n$text`n`n_Posted with bones.ps1 review. The owner decides; on yes the AI runs bones.ps1 merge._"
    $out = Join-Path $script:Root "logs/review-$n.md"
    Write-Utf8File $out $body
    Write-Utf8File (Join-Path $script:Root "logs/review-$n.sha") $head
    Remove-Item (Join-Path $script:Root "logs/review-$n.posted") -ErrorAction SilentlyContinue   # a new review has not been posted yet
    Write-Host ''; Write-Host $body; Write-Host ''
    if ($Opt.Post) { Invoke-PostReview } else { Write-Ok "saved: logs/review-$n.md  ->  to post it as a PR comment: pwsh scripts/bones.ps1 post-review $n" }
}

function Invoke-PostReview {
    if (-not $Opt.Number) { throw 'Usage: bones.ps1 post-review <pr>' }
    $f = Join-Path $script:Root "logs/review-$($Opt.Number).md"
    if (-not (Test-Path $f)) { throw "no saved review: run bones.ps1 review $($Opt.Number) first" }
    gh pr review $Opt.Number --comment --body-file $f | Out-Host
    if ($LASTEXITCODE -eq 0) {
        Write-Utf8File (Join-Path $script:Root "logs/review-$($Opt.Number).posted") (Get-Date -Format s)
        Write-Ok "review posted on PR #$($Opt.Number). The owner decides; on yes: bones.ps1 merge $($Opt.Number)."
    } else { throw "GitHub did not take the review of PR #$($Opt.Number). Nothing was merged. Try again." }
}

# wait until no check of the PR is pending (CI usually needs 1-3 minutes); returns 'pass', 'fail' or 'pending'
function Wait-Checks([int]$Pr, [int]$Minutes) {
    $end = (Get-Date).AddMinutes($Minutes); $said = $false; $done = $false
    $ErrorActionPreference = 'Continue'   # "no checks reported" goes to stderr, which stops Windows PowerShell 5.1
    while ($true) {
        $b = @((gh pr checks $Pr --json bucket --jq '.[].bucket' 2>$null | Out-String) -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        if ($b.Count -gt 0 -and -not ($b -contains 'pending')) {
            if ($b -contains 'fail' -or $b -contains 'cancel') { return 'fail' }
            # A job that waits for another one appears a few seconds after that one ends. So "all passed" has to hold twice.
            if ($done) { return 'pass' }
            $done = $true; Start-Sleep -Seconds 8; continue
        }
        $done = $false
        if ((Get-Date) -gt $end) { return 'pending' }
        if (-not $said) { Write-Info "waiting for CI on PR #$Pr (usually 1-3 minutes) ..."; $said = $true }
        Start-Sleep -Seconds 20
    }
}

# PR diff for the reviewer: generated files and binaries left out (they filled the old 60 KB limit), then cut at $Max
function Get-ReviewDiff([int]$Pr, [int]$Max) {
    $all = (gh pr diff $Pr 2>&1 | Out-String)
    $parts = [regex]::Split($all, '(?m)^(?=diff --git )')
    $keep = New-Object Text.StringBuilder; $skipped = @()
    foreach ($part in $parts) {
        if (-not $part) { continue }
        $f = ''; if ($part -match '^diff --git a/(\S+)') { $f = $Matches[1] }
        if ($f -match '(\.import|\.uid|\.png|\.jpg|\.jpeg|\.webp|\.wav|\.ogg|\.mp3|\.glb|\.gltf|\.blend1?|\.fbx|\.ttf|\.otf|\.exe|\.pck|\.zip)$|(^|/)\.godot/' -or $part -match '(?m)^Binary files ') { $skipped += $f; continue }
        [void]$keep.Append($part)
    }
    $d = $keep.ToString()
    if ($d.Length -gt $Max) {
        $seen = $d.Substring(0, $Max)
        $unseen = @([regex]::Matches($d.Substring($Max), '(?m)^diff --git a/(\S+)') | ForEach-Object { $_.Groups[1].Value })
        $d = $seen + "`n[diff cut at $([int]($Max / 1000)) KB. Files not shown: $($unseen -join ', ')]"
    }
    if ($skipped.Count -gt 0) { $d += "`n[generated or binary files not shown: $($skipped.Count), e.g. $((@($skipped) | Select-Object -First 8) -join ', ')]" }
    return $d
}

function Get-PrWorktrees([string]$Branch, [int]$Pr) {
    Push-Location $script:Root
    try { $lines = @(git worktree list --porcelain) } finally { Pop-Location }
    $res = @(); $path = ''
    foreach ($l in $lines) {
        if ($l -like 'worktree *') { $path = $l.Substring(9) }
        elseif ($l -like 'branch refs/heads/*') { $b = $l.Substring(18); if ($b -eq $Branch -or $b -eq "pr-$Pr") { $res += [pscustomobject]@{ Path = $path; Branch = $b } } }
    }
    return $res
}

function Remove-PrWorktrees([string]$Branch, [int]$Pr) {
    Push-Location $script:Root
    try {
        foreach ($w in @(Get-PrWorktrees $Branch $Pr)) {
            if ((Resolve-Path $w.Path).Path -eq $script:Root) { continue }
            git worktree remove --force $w.Path 2>$null | Out-Null
            git branch -D $w.Branch 2>$null | Out-Null
            Write-Ok "removed worktree $($w.Path)"
        }
        git worktree prune 2>$null | Out-Null
    } finally { Pop-Location }
}

# The owner said yes in the chat -> the AI runs this; the app asks the owner once more (permission rule "ask").
function Invoke-Merge {
    if (-not $Opt.Number) { throw 'Usage: bones.ps1 merge <pr>' }
    $n = $Opt.Number
    $pr = Get-Pr $n 'state,headRefName,headRefOid,url,title'
    if ($pr.state -ne 'OPEN') { Write-Info "PR #$n is $($pr.state)"; Remove-PrWorktrees $pr.headRefName $n; return }
    $rev = Join-Path $script:Root "logs/review-$n.md"; $seen = Join-Path $script:Root "logs/review-$n.sha"
    # Only the commit that was reviewed is merged. Whatever was pushed after it needs a new look.
    if (Test-Path $rev) {
        $reviewed = ''; if (Test-Path $seen) { $reviewed = (Read-Utf8File $seen).Trim() }
        if ($reviewed -ne $pr.headRefOid) { throw "PR #$n changed after its review. Not merged. Run bones.ps1 review $n again and show the owner the new review." }
    } else { Write-Warn2 "no review saved here (logs/review-$n.md): make sure the owner saw a review of commit $($pr.headRefOid.Substring(0, 7))" }
    if ((Test-Path $rev) -and -not (Test-Path (Join-Path $script:Root "logs/review-$n.posted"))) { Invoke-PostReview }
    $ci = Wait-Checks $n 20
    if ($ci -eq 'fail') { throw "CI failed on PR #$n. Not merged. Fix it first (gh pr checks $n)." }
    if ($ci -eq 'pending') { throw "CI is still running on PR #$n after 20 minutes. Not merged; run bones.ps1 merge $n again later." }
    gh pr merge $n --merge --delete-branch --match-head-commit $pr.headRefOid | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "GitHub did not merge PR #$n. If it got a new commit, review it again. Otherwise look at $($pr.url)." }
    # It is merged. What follows only tidies this folder, so a message from git must not make it look like a failed merge.
    $ErrorActionPreference = 'Continue'
    Remove-PrWorktrees $pr.headRefName $n
    Push-Location $script:Root
    $fresh = $false
    try { git switch main -q 2>$null; if ($LASTEXITCODE -eq 0) { git pull --ff-only -q 2>$null; $fresh = ($LASTEXITCODE -eq 0) } } finally { Pop-Location }
    if (-not $fresh) { Write-Warn2 'this folder is not on the newest main yet (unsaved changes or offline): git switch main, then git pull' }
    Write-Ok "PR #$n merged into main: $($pr.title). Next: update docs/STATUS.md (what changed, what is next)."
    $global:LASTEXITCODE = 0
}

function Invoke-Cleanup {
    Push-Location $script:Root
    try { $lines = @(git worktree list --porcelain) } finally { Pop-Location }
    $n = 0; $path = ''
    foreach ($l in $lines) {
        if ($l -like 'worktree *') { $path = $l.Substring(9); continue }
        if ($l -notlike 'branch refs/heads/*') { continue }
        $b = $l.Substring(18)
        if ($b -eq 'main' -or ((Resolve-Path $path).Path -eq $script:Root)) { continue }
        $state = ''
        if ($b -match '^pr-(\d+)$') { $state = (gh pr view $Matches[1] --json state --jq .state 2>$null | Out-String).Trim() }
        else { $state = (gh pr list --head $b --state all --json state --jq '.[0].state' 2>$null | Out-String).Trim() }
        if ($state -eq 'MERGED' -or $state -eq 'CLOSED') {
            Push-Location $script:Root
            try { git worktree remove --force $path 2>$null | Out-Null; git branch -D $b 2>$null | Out-Null } finally { Pop-Location }
            Write-Ok "removed $path ($b, PR $($state.ToLower()))"; $n++
        }
    }
    Push-Location $script:Root; try { git worktree prune 2>$null | Out-Null } finally { Pop-Location }
    Write-Ok "cleanup done: $n worktree(s) removed"
}

function Invoke-Go {
    $p = Get-Profile
    Push-Location $script:Root
    try { git pull --ff-only --quiet 2>$null } catch { } finally { Pop-Location }
    $lang = [string]$p.owner.language
    $cli = Get-TeamCli 'main'
    $done = ($p.interview_done -ne $false) -and (Test-Path (Join-Path $script:Root 'bones/profile.yaml'))   # kit 0.1.0 profiles have no interview_done line
    if (-not $done) {
        $msg = if ($lang -eq 'id') { 'Profil proyek belum ada. Minta saya menjalankan MULAI.cmd, atau jalankan skill interview. Pandu saya penuh dalam Bahasa Indonesia; saya tidak membaca dokumen.' } else { 'The project profile is missing. Ask me to run START.cmd, or run the interview skill. Guide me fully; I do not read documents.' }
    } elseif ($Opt.Number) {
        $msg = if ($lang -eq 'id') { "Kerjakan Issue #$($Opt.Number) sampai selesai. Baca dulu isi Issue-nya. Pandu saya penuh dalam Bahasa Indonesia." } else { "Do Issue #$($Opt.Number) until it is done. Read the Issue first. Guide me fully." }
    } elseif ($Opt.First) {
        $msg = if ($lang -eq 'id') { 'Proyek baru saja disiapkan oleh MULAI (profil dan Issue #1 sudah ada). Sapa saya singkat, jelaskan dalam 3 baris apa yang akan kita lakukan, tunjukkan gim contoh, lalu mulai Issue #1 bersama saya. Pandu saya penuh langkah demi langkah dalam Bahasa Indonesia; saya tidak membaca dokumen.' } else { 'START just set up this project (profile and Issue #1 exist). Greet me briefly, explain in 3 lines what we will do, show the sample game, then start Issue #1 with me. Guide me fully step by step; I do not read documents.' }
    } else {
        $msg = if ($lang -eq 'id') { 'Lanjutkan proyek gim saya: apa selanjutnya? Katakan di mana kita sekarang dan satu langkah berikutnya. Pandu saya penuh dalam Bahasa Indonesia.' } else { 'Continue my game project: what now? Tell me where we are and the one next step. Guide me fully.' }
    }
    $ui = [string]$p.ui; if (-not $ui) { $ui = 'app' }
    $app = ''; if ($p.team) { $app = [string]$p.team.app }
    if (-not $app) { foreach ($sp in $Vendors.subscriptions.PSObject.Properties) { if ($sp.Value.main -eq $cli) { $app = [string]$sp.Value.app } } }
    if ($ui -eq 'app' -and $app -and $Apps.Contains($app) -and (Open-MainApp $app)) {
        try { Set-Clipboard -Value $msg } catch { }
        $how = [string]$Apps[$app].howto.en; $tip = 'Your first message is copied.'
        if ($lang -eq 'id') { $how = [string]$Apps[$app].howto.id; $tip = 'Pesan pembuka sudah disalin.' }
        Write-Host ''
        Write-Host "  $tip $how" -ForegroundColor Green
        Write-Host "  Folder: $($script:Root)" -ForegroundColor Green
        if ($lang -eq 'id') { Write-Info 'Lebih suka jendela terminal? ketik:  pwsh scripts/bones.ps1 ui terminal   (kembali: ui app)' } else { Write-Info 'Prefer a terminal window? type:  pwsh scripts/bones.ps1 ui terminal   (back: ui app)' }
        return
    }
    Start-Cli $cli $script:Root $msg
}

function Open-MainApp([string]$App) {
    if ($App -eq 'claude_app' -and (Get-CliExe 'claude')) {
        Push-Location $script:Root
        try { $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; & (Get-CliExe 'claude') --desktop *> $null; $ok = ($LASTEXITCODE -eq 0); $ErrorActionPreference = $prev } finally { Pop-Location }
        if ($ok) { return $true }
    }
    $t = $Apps[$App]
    foreach ($p in @($t.paths | Where-Object { $_ })) { $x = [Environment]::ExpandEnvironmentVariables($p); if (Test-Path $x) { $exe = Get-ChildItem $x -Filter 'claude.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1; if ($exe) { Start-Process $exe.FullName; return $true } } }
    try { $sa = Get-StartApps -ErrorAction Stop | Where-Object { $_.Name -eq $t.startmenu -or $_.Name -like "$($t.startmenu) *" } | Select-Object -First 1 } catch { $sa = $null }
    if ($sa) { Start-Process "shell:AppsFolder\$($sa.AppID)"; return $true }
    return $false
}

function Invoke-Tier {
    $setup = Join-Path $script:Root 'bones/setup/setup.ps1'
    if ($Opt.NewWindow) { Start-Process powershell -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -NoExit -File ' + (Format-Arg $setup) + ' -Change'); Write-Ok 'MULAI opened in a new window (change tier / subscription). Follow it there.'; return }
    & powershell -NoProfile -ExecutionPolicy Bypass -File $setup -Change
}

function Invoke-Update {
    $repo = [string]$Vendors.kit_repo
    $cur = (Read-Utf8File (Join-Path $script:Root 'bones/KIT_VERSION')).Trim()
    $tag = (gh release view --repo $repo --json tagName --jq .tagName 2>$null | Out-String).Trim()
    if (-not $tag) { throw "cannot read the latest release of $repo (internet / gh auth login?)" }
    if ($tag.TrimStart('v') -eq $cur) { Write-Ok "kit is up to date ($tag)"; return }
    Push-Location $script:Root
    try { $origin = (git remote get-url origin 2>$null | Out-String).Trim() } finally { Pop-Location }
    if ($origin -match [regex]::Escape($repo)) { throw 'this is the kit repository itself; update is for game repositories made from the template' }
    Write-Info "updating kit $cur -> $tag"
    $tmp = Join-Path ([IO.Path]::GetTempPath()) "bones_update_$tag"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    $zip = Join-Path $tmp 'kit.zip'
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$repo/archive/refs/tags/$tag.zip" -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath (Join-Path $tmp 'x')
    $src = (Get-ChildItem -Directory (Join-Path $tmp 'x') | Select-Object -First 1).FullName
    $list = @((Read-Utf8File (Join-Path $src 'bones/kit_files.txt')) -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') })
    $branch = "kit-update-$tag"
    $dir = New-Worktree $branch $branch 'origin/main'
    foreach ($rel in $list) {
        $from = Join-Path $src $rel; $to = Join-Path $dir $rel
        if (Test-Path $from -PathType Container) {
            # merge (never deletes your own extra files, e.g. an extra workflow)
            New-Item -ItemType Directory -Force -Path $to | Out-Null
            Copy-Item -Recurse -Force (Join-Path $from '*') $to
        } elseif (Test-Path $from) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
            Copy-Item -Force $from $to
        }
    }
    foreach ($gone in @('.gemini')) { $g = Join-Path $dir $gone; if (Test-Path $g) { Remove-Item -Recurse -Force $g } }
    $ps = 'powershell'; if (Get-Command pwsh -ErrorAction SilentlyContinue) { $ps = 'pwsh' }
    & $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dir 'scripts/bones.ps1') sync | Out-Host
    Push-Location $dir
    try {
        git add -A | Out-Null
        git commit -q -m "Update obsidian-bones kit to $tag"
        git push -q -u origin $branch
        $bodyFile = Join-Path $tmp 'pr.md'
        Write-Utf8File $bodyFile "Updates the obsidian-bones kit from $cur to $tag (scripts, setup, skills, rules, workflows).`nNot touched: game/, docs/, assets/, your profile and budgets.`nRelease notes: https://github.com/$repo/releases/tag/$tag`n`n## Owner`nAsk your AI to explain this PR, then click Merge. If your profile uses a tool that no longer works, run MULAI.cmd -> 2 after merging."
        gh pr create --title "Update kit to $tag" --body-file $bodyFile --head $branch | Out-Host
    } finally { Pop-Location }
    Invoke-Labels
    Write-Ok "kit update is a pull request now. Merge it to finish; nothing in game/ or docs/ changed."
}

function Invoke-Status {
    $p = Get-Profile
    Write-Host "Stage $($p.stage) | tier $($p.tier) | team $($p.team.config)" -ForegroundColor Cyan
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        Write-Host '-- open Issues'; gh issue list --limit 10
        Write-Host '-- open PRs'; gh pr list --limit 10
        Write-Host '-- last CI runs'; gh run list --limit 5
    }
    Write-Host '-- worktrees'; Push-Location $script:Root; git worktree list; Pop-Location
    $st = Join-Path $script:Root 'docs/STATUS.md'
    if (Test-Path $st) { Write-Host '-- docs/STATUS.md'; Get-Content $st -TotalCount 15 }
}

function Invoke-Godot([string[]]$GodotArgs) {
    $g = Find-Godot
    if (-not $g) { throw 'Godot not found. Run doctor.' }
    & $g @GodotArgs | Out-Host
    return $LASTEXITCODE
}

# Start Godot in its own window and check it is still running a few seconds later (an AI must not say "it is open" without this)
function Start-GodotWindow([string[]]$GodotArgs, [string]$What) {
    $g = Find-Godot; if (-not $g) { throw 'Godot not found. Run doctor.' }
    $p = Start-Process $g -ArgumentList (@($GodotArgs | ForEach-Object { Format-Arg $_ }) -join ' ') -PassThru
    Start-Sleep -Seconds 5
    if ($p.HasExited) { Write-Bad "the $What window closed right away (exit $($p.ExitCode)). Run: bones.ps1 check, or open Godot and press F5 to see the error."; return $false }
    Write-Ok "$What window is open (process $($p.Id)). Ask the owner to look at it."
    return $true
}

function Invoke-Bench {
    $out = Join-Path $script:Root 'logs/bench.json'
    New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
    $proj = Join-Path $script:Root 'game'
    Invoke-Godot @('--headless', '--path', $proj, '--import') | Out-Null
    $code = Invoke-Godot @('--headless', '--path', $proj, 'res://bench/benchmark.tscn', '--', "--out=$out")
    if (-not (Test-Path $out)) { throw "benchmark wrote no result (exit $code)" }
    $r = Get-Content $out -Raw | ConvertFrom-Json
    $b = Get-BonesYaml 'bones/budgets.yaml'
    $ok = $true
    foreach ($k in @('frame_ms_avg', 'frame_ms_p99', 'memory_mb_peak', 'startup_ms')) {
        $v = [double]$r.$k; $lim = [double]$b[$k]
        if ($v -le $lim) { Write-Ok ("{0,-15} {1,8:N2}  <= {2}" -f $k, $v, $lim) } else { Write-Bad ("{0,-15} {1,8:N2}  >  {2}  (budget broken)" -f $k, $v, $lim); $ok = $false }
    }
    return $ok
}

function Invoke-Soak {
    $out = Join-Path $script:Root 'logs/soak.csv'
    New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
    $proj = Join-Path $script:Root 'game'
    Invoke-Godot @('--headless', '--path', $proj, '--import') | Out-Null
    Invoke-Godot @('--headless', '--path', $proj, 'res://bench/soak.tscn', '--', "--minutes=$($Opt.Minutes)", "--out=$out") | Out-Null
    $rows = @(Import-Csv $out)
    if ($rows.Count -lt 3) { throw 'soak produced too few samples' }
    $warm = [double]$rows[[int][math]::Floor($rows.Count / 4)].memory_mb
    $end = [double]$rows[-1].memory_mb
    $growth = if ($warm -gt 0) { ($end - $warm) / $warm * 100 } else { 0 }
    $lim = [double](Get-BonesYaml 'bones/budgets.yaml').soak_memory_growth_pct
    $msg = "soak $($Opt.Minutes) min, $($rows.Count) samples: memory $([math]::Round($warm,1)) -> $([math]::Round($end,1)) MB ($([math]::Round($growth,1))%), objects $($rows[-1].objects)"
    if ($growth -le $lim) { Write-Ok $msg; return $true } else { Write-Bad "$msg > $lim%"; return $false }
}

function Invoke-Disclosure {
    $rows = @(Import-Csv (Join-Path $script:Root 'assets/LEDGER.csv'))
    $ai = @($rows | Where-Object { $_.ai_tool -and $_.ai_tool -ne 'none' })
    if ($ai.Count -eq 0) { 'This game contains no AI-generated content shipped to players.'; return }
    $tools = ($ai | ForEach-Object { $_.ai_tool } | Sort-Object -Unique) -join ', '
    $kinds = ($ai | ForEach-Object { ($_.path -split '/')[2] } | Sort-Object -Unique) -join ', '
    "AI disclosure: $($ai.Count) of $($rows.Count) shipped assets were made with AI tools ($tools), in these asset classes: $kinds. All were reviewed and edited by the developer. Code was written with AI coding assistants under human review."
}

# ---- Roblox module (engines/roblox) ----
function Invoke-Engine {
    $e = [string]($restArr | Where-Object { $_ -match '^(roblox|godot)$' } | Select-Object -First 1)
    if ($e -ne 'roblox') { throw 'Usage: bones.ps1 engine roblox   (Godot is the default; to go back to Godot start a new project with MULAI)' }
    $R = $script:Root
    $tpl = Join-Path $R 'engines/roblox/template'
    if (-not (Test-Path $tpl)) { throw 'engines/roblox/template is missing (update the kit: bones.ps1 update)' }
    Get-ChildItem -Force $tpl | ForEach-Object { Copy-Item -Recurse -Force $_.FullName $R }
    $godot = Join-Path $R 'game'
    if (Test-Path (Join-Path $godot 'project.godot')) { Remove-Item -Recurse -Force $godot; Write-Ok 'removed the Godot sample (game/)' }
    $p = Join-Path $R 'bones/profile.yaml'
    if (Test-Path $p) {
        $t = Read-Utf8File $p
        $t = [regex]::Replace($t, '(?m)^  engine:.*$', '  engine: roblox')
        $t = [regex]::Replace($t, '(?m)^  platforms:.*$', '  platforms: [roblox]')
        Write-Utf8File $p $t
    }
    Write-Ok 'Roblox project: rokit.toml, default.project.json (src/server, src/client, src/shared), tests/, roblox CI'
    $rk = Get-Command rokit -ErrorAction SilentlyContinue
    if ($rk) { Push-Location $R; try { $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; rokit install --no-trust-check 2>&1 | Out-Host; $ErrorActionPreference = $prev } finally { Pop-Location } }
    else { Write-Warn2 'rokit not installed yet: MULAI installs it; then run rokit install here' }
    Invoke-Sync
}

function Invoke-Luau {
    $R = $script:Root
    if (-not (Test-Path (Join-Path $R 'default.project.json'))) { throw 'not a Roblox project (no default.project.json). See engines/roblox/README.md' }
    $ok = $true
    Push-Location $R
    try {
        $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $steps = @(
            @('format (StyLua)', 'stylua', @('--check', 'src', 'tests')),
            @('lint (selene)', 'selene', @('src', 'tests')),
            @('build (Rojo)', 'rojo', @('build', 'default.project.json', '--output', 'build/game.rbxl')),
            @('logic tests (Lune)', 'lune', @('run', 'tests/run'))
        )
        foreach ($s in $steps) {
            if (-not (Get-Command $s[1] -ErrorAction SilentlyContinue)) { Write-Bad "$($s[0]): $($s[1]) missing -> rokit install"; $ok = $false; continue }
            New-Item -ItemType Directory -Force -Path (Join-Path $R 'build') | Out-Null
            $a = $s[2]; $out = (& $s[1] @a 2>&1 | Out-String)
            if ($LASTEXITCODE -eq 0) { Write-Ok $s[0] } else { Write-Bad $s[0]; Write-Host $out; $ok = $false }
        }
        $ErrorActionPreference = $prev
    } finally { Pop-Location }
    Write-Info 'Type check (luau-lsp) and Jest-Roblox in Roblox run in CI (roblox.yml).'
    return $ok
}

function Open-RobloxPlace([bool]$Serve) {
    $R = $script:Root
    if (-not (Get-Command rojo -ErrorAction SilentlyContinue)) { throw 'rojo missing -> rokit install (see doctor)' }
    New-Item -ItemType Directory -Force -Path (Join-Path $R 'build') | Out-Null
    $place = Join-Path $R 'build/game.rbxl'
    Push-Location $R; try { rojo build default.project.json --output $place | Out-Host } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $place)) { Write-Bad 'rojo build failed (see above)'; return $false }
    if ($Serve) {
        Start-Process powershell -ArgumentList ('-NoProfile -NoExit -Command "Set-Location ' + (Format-Arg $R) + '; rojo serve default.project.json"') | Out-Null
        Write-Ok 'rojo serve runs in a new window: in Studio click Rojo -> Connect to sync code live.'
    }
    Start-Process $place
    Write-Ok "Roblox Studio opens build/game.rbxl. Press F5 (Play) to try it; ask the owner to look."
    return $true
}

# Labels used by the templates and the GitHub flow (skill github-flow). Safe to run again.
function Invoke-Labels {
    $labels = [ordered]@{
        'system' = @('B60205', 'Saving, progression, shop, economy, long story, UI polish: only after the Loop gate')
        'loop-experiment' = @('0E8A16', 'One gray-box variant of the core loop')
        'later' = @('C5DEF5', 'Parked idea')
        'siap-dikode' = @('5319E7', 'Ready to code: the Claude GitHub Action / cloud task starts this Issue')
        'low-risk' = @('FBCA04', 'Docs, tests, typos: auto-merge allowed when CI is green')
    }
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $n = 0
    foreach ($k in $labels.Keys) { gh label create $k --color $labels[$k][0] --description $labels[$k][1] --force *> $null; if ($LASTEXITCODE -eq 0) { $n++ } }
    $ErrorActionPreference = $prev
    if ($n -gt 0) { Write-Ok "labels ready: $n ($(@($labels.Keys) -join ', '))" } else { Write-Warn2 'labels not created (gh not signed in, or not a GitHub repo)' }
}

function Invoke-Protect {
    $repo = (gh repo view --json nameWithOwner --jq .nameWithOwner 2>$null | Out-String).Trim()
    if (-not $repo) { throw 'not a GitHub repository here (gh repo view failed)' }
    $ctx = @('kit checks (AGENTS size, LESSONS, skills, ledger, encoding, privacy)')
    if ((Get-Engine) -eq 'roblox') { $ctx += @('What has to run', 'Roblox: format, lint, types, build, Lune tests') } else { $ctx += 'Godot import + GdUnit4 tests' }
    $body = [ordered]@{ required_status_checks = [ordered]@{ strict = $false; contexts = $ctx }; enforce_admins = $true; required_pull_request_reviews = $null; restrictions = $null; allow_force_pushes = $false; allow_deletions = $false }
    $f = Join-Path ([IO.Path]::GetTempPath()) 'bones_protect.json'
    Write-Utf8File $f (ConvertTo-PrettyJson $body)
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = (gh api -X PUT "repos/$repo/branches/main/protection" --input $f 2>&1 | Out-String)
    $code = $LASTEXITCODE; $ErrorActionPreference = $prev
    if ($code -eq 0) {
        Write-Ok "main is protected: merging needs green CI ($($ctx -join '; ')), also for the owner, because AIs use the owner's account. Auto-merge is now possible for low-risk PRs."
        Write-Info 'If CI itself is broken: GitHub -> Settings -> Branches -> main -> untick "Do not allow bypassing the above settings", merge, tick it again.'
        return
    }
    Write-Warn2 'GitHub refused the branch rule. Private repositories need GitHub Pro: free for students via the GitHub Student Developer Pack (education.github.com/pack). Public repositories work on GitHub Free.'
    Write-Info ($o.Trim() -split "`n" | Select-Object -First 2)
}

switch ($Command.ToLower()) {
    'go'         { Invoke-Go }
    'tier'       { Invoke-Tier }
    'update'     { Invoke-Update }
    'post-review' { Invoke-PostReview }
    'merge'      { Invoke-Merge }
    'cleanup'    { Invoke-Cleanup }
    'init' {
        Write-Host 'obsidian-bones init' -ForegroundColor Cyan
        $p = Join-Path $script:Root 'bones/profile.yaml'
        if (-not (Test-Path $p)) {
            $t = (Read-Utf8File (Join-Path $script:Root 'bones/profile.example.yaml')) -replace '(?m)^interview_done:.*$', 'interview_done: false'
            Write-Utf8File $p $t
            Write-Ok 'created bones/profile.yaml from the example (interview_done: false - the interview will fill it)'
        }
        Invoke-Sync
        $fails = Invoke-Doctor
        Write-Host ''
        Write-Host 'Next: double-click LANJUT.cmd / CONTINUE.cmd (opens your AI guide here).' -ForegroundColor Cyan
        if ($fails -gt 0) { exit 1 }
    }
    'doctor'     { if ((Invoke-Doctor) -gt 0) { exit 1 } }
    'sync'       { Invoke-Sync }
    'stage'      { Invoke-Stage }
    'task'       { Invoke-Task }
    'review'     { Invoke-Review }
    'status'     { Invoke-Status }
    'check'      { if (-not (Invoke-AllChecks)) { exit 1 } }
    'bench'      { if (-not (Invoke-Bench)) { exit 1 } }
    'soak'       { if (-not (Invoke-Soak)) { exit 1 } }
    'disclosure' { Invoke-Disclosure }
    'engine'     { Invoke-Engine }
    'luau'       { if (-not (Invoke-Luau)) { exit 1 } }
    'protect'    { Invoke-Protect }
    'labels'     { Invoke-Labels }
    'ui'         {
        $m = [string]($restArr | Where-Object { $_ -match '^(app|terminal|aplikasi)$' } | Select-Object -First 1)
        if (-not $m) { throw 'Usage: bones.ps1 ui <app|terminal>' }
        if ($m -eq 'aplikasi') { $m = 'app' }
        $p = Join-Path $script:Root 'bones/profile.yaml'
        if (-not (Test-Path $p)) { throw 'no bones/profile.yaml yet: run MULAI.cmd' }
        $t = Read-Utf8File $p
        if ($t -match '(?m)^ui:') { $t = [regex]::Replace($t, '(?m)^ui:.*$', "ui: $m") } else { $t = $t.TrimEnd() + "`nui: $m`n" }
        Write-Utf8File $p $t
        Write-Ok "ui: $m  (LANJUT.cmd opens the $m next time; switch again any time)"
    }
    'mode'       {
        $m = [string]($restArr | Where-Object { $_ -match '^(auto|manual|otomatis|automatic)$' } | Select-Object -First 1)
        if (-not $m) { throw 'Usage: bones.ps1 mode <auto|manual>' }
        if ($m -in @('otomatis', 'automatic')) { $m = 'auto' }
        $p = Join-Path $script:Root 'bones/profile.yaml'
        if (-not (Test-Path $p)) { Copy-Item (Join-Path $script:Root 'bones/profile.example.yaml') $p }
        $t = Read-Utf8File $p
        if ($t -match '(?m)^work_mode:') { $t = [regex]::Replace($t, '(?m)^work_mode:.*$', "work_mode: $m") } else { $t = $t.TrimEnd() + "`nwork_mode: $m`n" }
        Write-Utf8File $p $t
        Write-Ok "work_mode: $m  (switch again any time: bones.ps1 mode auto|manual)"
    }
    'play'       { if ((Get-Engine) -eq 'roblox') { if (-not (Open-RobloxPlace $false)) { exit 1 } } elseif (-not (Start-GodotWindow @('--path', (Join-Path $script:Root 'game')) 'game')) { exit 1 } }
    'editor'     { if ((Get-Engine) -eq 'roblox') { if (-not (Open-RobloxPlace $true)) { exit 1 } } elseif (-not (Start-GodotWindow @('-e', '--path', (Join-Path $script:Root 'game')) 'Godot editor')) { exit 1 } }
    default      { Get-Help $MyInvocation.MyCommand.Path; Write-Host (Get-Content $MyInvocation.MyCommand.Path -TotalCount 28 | Select-Object -Skip 1 | Out-String) }
}
