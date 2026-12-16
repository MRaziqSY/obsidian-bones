<#
.SYNOPSIS
  obsidian-bones launcher. Run from the repo root:  pwsh scripts/bones.ps1 <command> [options]

  init                          check tools, create bones/profile.yaml, sync, print next steps
  doctor                        checklist with a fix for every problem
  stage <n>                     switch stage 0-8 and regenerate MCP configs
  sync                          copy skills to .agents/skills + .claude/skills, regenerate MCP configs
  task <issue> --model <cli>    worktree + branch for one Issue, start the CLI as executor
  review <pr> --model <cli>     worktree for a PR, start the CLI as reviewer
  status                        stage, Issues, PRs, CI, worktrees
  check                         AGENTS size, LESSONS counters, skills, ledger, encoding, privacy
  bench                         run the benchmark scene and compare with bones/budgets.yaml
  soak [-Minutes 10]            long run, memory trend
  disclosure                    AI-use disclosure text from assets/LEDGER.csv
  play | editor                 run the game / open the Godot editor (window)
  mode <auto|manual>            switch how the AI works with you (any time, as often as you like)
  CLIs: claude | codex | gemini | copilot.  -NewWindow starts the CLI in a new window (use it from inside an AI session);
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
$Opt = @{ Model = $null; Minutes = 10; Yes = $false; NoLaunch = $false; NewWindow = $false; Number = $null }
$i = 0; $restArr = @($Rest | Where-Object { $null -ne $_ })
while ($i -lt $restArr.Count) {
    $a = [string]$restArr[$i]
    switch -Regex ($a) {
        '^--?model$'    { $Opt.Model = [string]$restArr[$i + 1]; $i++ ; break }
        '^--?minutes$'  { $Opt.Minutes = [int]$restArr[$i + 1]; $i++ ; break }
        '^--?yes$'      { $Opt.Yes = $true; break }
        '^--?nolaunch$' { $Opt.NoLaunch = $true; break }
        '^--?newwindow$' { $Opt.NewWindow = $true; break }
        '^\d+$'         { $Opt.Number = [int]$a; break }
    }
    $i++
}

$CLIs = [ordered]@{
    claude  = @{ Exe = 'claude';  Install = 'winget install Anthropic.ClaudeCode  (or the official installer at code.claude.com)'; Run = { param($p) @($p) } }
    codex   = @{ Exe = 'codex';   Install = 'official installer: learn.chatgpt.com (Codex CLI for Windows)'; Run = { param($p) @($p) } }
    gemini  = @{ Exe = 'gemini';  Install = 'npm install -g @google/gemini-cli'; Run = { param($p) @('-i', $p) } }
    copilot = @{ Exe = 'copilot'; Install = 'npm install -g @github/copilot  (or winget install GitHub.Copilot)'; Run = { param($p) @('-i', $p) } }
}

function Get-RepoName { return (Split-Path -Leaf $script:Root) }

function Start-Cli([string]$Cli, [string]$Dir, [string]$Prompt) {
    if (-not $CLIs.Contains($Cli)) { throw "Unknown --model '$Cli'. Use: $($CLIs.Keys -join ', ')" }
    $c = $CLIs[$Cli]
    $argList = & $c.Run $Prompt
    if (-not $env:GITHUB_TOKEN -and (Get-Command gh -ErrorAction SilentlyContinue)) {
        try { $env:GITHUB_TOKEN = (gh auth token 2>$null) } catch { }
    }
    $promptFile = Join-Path $Dir '.bones-prompt.txt'
    Write-Utf8File $promptFile $Prompt
    if ($Opt.NoLaunch -or -not (Get-Command $c.Exe -ErrorAction SilentlyContinue)) {
        if (-not (Get-Command $c.Exe -ErrorAction SilentlyContinue)) { Write-Warn2 "$($c.Exe) is not installed. Install: $($c.Install)" }
        Write-Info "Start it yourself:  cd `"$Dir`"  then  $($c.Exe)  and paste the text of .bones-prompt.txt"
        return
    }
    if ($Opt.NewWindow) {
        $shell = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
        $pre = ($argList | Select-Object -SkipLast 1) -join ' '
        $cmd = "Set-Location -LiteralPath '$Dir'; `$p = Get-Content -Raw '.bones-prompt.txt'; $($c.Exe) $pre `$p"
        Start-Process $shell -ArgumentList '-NoExit', '-Command', $cmd
        Write-Ok "$($c.Exe) started in a new window in $Dir"
        return
    }
    Push-Location $Dir
    try { & $c.Exe @argList } finally { Pop-Location }
}

function Get-Slug([string]$t) { $s = ($t.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'); if ($s.Length -gt 40) { $s = $s.Substring(0, 40).Trim('-') }; return $s }

function Invoke-Sync {
    $p = Get-Profile
    $stage = [int]$p.stage
    $extra = @(); if ($p.mcp_extra) { $extra = @($p.mcp_extra) }
    $n = Sync-Skills
    $on = New-McpConfigs $stage $extra
    Write-Ok "skills copied: $n -> .agents/skills, .claude/skills"
    Write-Ok "MCP for stage ${stage}: $(@($on) -join ', ')  (.mcp.json, .gemini/settings.json, .codex/config.toml, .vscode/mcp.json)"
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
    $g = Find-Godot
    if ($g) { $gv = (& $g --version 2>$null | Out-String).Trim(); if ($gv -match '^4\.8') { Write-Ok "godot $gv" } else { Write-Warn2 "godot $gv (template is tested on 4.8)" } }
    else { Write-Bad 'godot missing -> run MULAI.cmd / bones/setup/setup.ps1, or set $env:GODOT to the Godot console exe'; $fail++ }
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        gh auth status *> $null
        if ($LASTEXITCODE -eq 0) { Write-Ok 'gh logged in' } else { Write-Bad 'gh not logged in -> gh auth login'; $fail++ }
    }
    $any = $false
    foreach ($k in $CLIs.Keys) { $v = Get-ToolVersion $CLIs[$k].Exe; if ($v) { Write-Ok "AI CLI $k  $v"; $any = $true } }
    if (-not $any) { Write-Warn2 'no AI CLI found. Zero tier: npm install -g @google/gemini-cli   (or use the web mode in bones/web/)' }
    if (Test-Path (Join-Path $script:Root 'bones/profile.yaml')) { Write-Ok "profile.yaml (stage $((Get-Profile).stage))" } else { Write-Warn2 'no bones/profile.yaml yet -> start your AI CLI here and say: "start the interview"' }
    $tiers = Read-Utf8File (Join-Path $script:Root 'bones/tiers.md')
    if ($tiers -match 'price_checked:\s*(\d{4}-\d{2}-\d{2})') {
        $age = ((Get-Date) - [datetime]::ParseExact($Matches[1], 'yyyy-MM-dd', $null)).Days
        if ($age -gt 90) { Write-Warn2 "prices in bones/tiers.md are $age days old -> re-check the official pages" } else { Write-Ok "prices checked $age days ago" }
    }
    $exp = @(Get-ExpiredRules)
    if ($exp.Count -gt 0) { Write-Warn2 "rules past review-by: $($exp -join ', ') -> ask the owner: keep, change or delete (I7)" } else { Write-Ok 'no expired rules' }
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
    $t = [regex]::Replace($t, '(?m)^stage:\s*\d+', "stage: $($Opt.Number)")
    Write-Utf8File $p $t
    Write-Ok "stage set to $($Opt.Number) in bones/profile.yaml"
    if ($Opt.Number -ge 2 -and $Opt.Number -le 5) { Install-GodotMcpAddon }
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
    if (-not $Opt.Number -or -not $Opt.Model) { throw 'Usage: bones.ps1 task <issue> --model <claude|codex|gemini|copilot>' }
    $n = $Opt.Number
    $issue = gh issue view $n --json title,body,url | ConvertFrom-Json
    $branch = "issue-$n-" + (Get-Slug $issue.title)
    $dir = New-Worktree "issue-$n" $branch 'origin/main'
    $prompt = @"
Use the executor skill. You are the EXECUTOR for GitHub Issue #$n ($($issue.url)) in this worktree on branch $branch.
Title: $($issue.title)

$($issue.body)

Rules: read AGENTS.md. Work only in this folder. Test first for logic. Run 'pwsh scripts/bones.ps1 check' before the PR.
Open a PR that closes #$n, fill the template (Done when, author model = $($Opt.Model)), then stop. Do not merge.
"@
    Start-Cli $Opt.Model $dir $prompt
}

function Invoke-Review {
    if (-not $Opt.Number -or -not $Opt.Model) { throw 'Usage: bones.ps1 review <pr> --model <claude|codex|gemini|copilot>' }
    $n = $Opt.Number
    $pr = gh pr view $n --json title,body,url,headRefName,author | ConvertFrom-Json
    Push-Location $script:Root
    try { git fetch origin "pull/$n/head:pr-$n" --force --quiet 2>$null } finally { Pop-Location }
    $dir = New-Worktree "pr-$n" "pr-$n" "pr-$n"
    $diff = (gh pr diff $n 2>&1 | Out-String)
    if ($diff.Length -gt 60000) { $diff = $diff.Substring(0, 60000) + "`n[diff cut at 60 KB - read the rest with gh pr diff $n]" }
    $checks = (gh pr checks $n 2>&1 | Out-String)
    $prompt = @"
Use the reviewer skill. You are the REVIEWER of pull request #$n ($($pr.url)). You have not seen the author's session.
Title: $($pr.title)
Author model/vendor is stated in the PR body. If it is the same vendor as you ($($Opt.Model)), say so and stop.

$($pr.body)

Check the diff, the linked Issue, the tests and CI. Both are pasted below (taken $(Get-Date -Format 'yyyy-MM-dd HH:mm')), so you can review even without network.
Write findings most-severe first and a verdict (approve / request changes). Show them to the owner.
Post ONLY after the owner says yes, as a comment: gh pr review $n --comment --body-file <file>
(GitHub does not allow approving or requesting changes on a PR opened from the same account; the owner merges.)

--- gh pr checks $n ---
$checks
--- gh pr diff $n ---
$diff
"@
    Start-Cli $Opt.Model $dir $prompt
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

switch ($Command.ToLower()) {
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
        Write-Host 'Next: open your AI tool IN THIS FOLDER and type:  start the interview' -ForegroundColor Cyan
        Write-Info '  Claude Code: claude    Codex: codex    Gemini CLI: gemini    Copilot CLI: copilot'
        Write-Info '  No CLI? Use the web prompts in bones/web/README.md'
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
    'play'       { $g = Find-Godot; if (-not $g) { throw 'Godot not found. Run doctor.' }; Start-Process $g -ArgumentList '--path', (Join-Path $script:Root 'game'); Write-Ok 'game window started' }
    'editor'     { $g = Find-Godot; if (-not $g) { throw 'Godot not found. Run doctor.' }; Start-Process $g -ArgumentList '-e', '--path', (Join-Path $script:Root 'game'); Write-Ok 'Godot editor started' }
    default      { Get-Help $MyInvocation.MyCommand.Path; Write-Host (Get-Content $MyInvocation.MyCommand.Path -TotalCount 18 | Select-Object -Skip 1 | Out-String) }
}
