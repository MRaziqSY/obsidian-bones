# obsidian-bones setup for Windows 10/11 (started by MULAI.cmd / START.cmd). Works in Windows PowerShell 5.1.
# 1) language + tier  2) DOWNLOAD CHECKLIST: what is installed / missing for your tier
# 3) install missing tools AUTOMATICALLY (winget/npm, recommended) or MANUALLY with step-by-step guidance
# 4) the checklist is shown again; the game project starts ONLY when every required item is ticked
# 5) GitHub login, your own repo from the template (if you came from Download ZIP), bones.ps1 init
# Test without installing anything:  setup.ps1 -Simulate "godot,gemini"   (pretends those are missing, never installs)
param([string]$Simulate = '')
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = (Resolve-Path (Join-Path $Here '..\..')).Path
$LogDir = Join-Path $Root 'logs'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
try { Start-Transcript -Path (Join-Path $LogDir 'setup_log.txt') -Append | Out-Null } catch { }
$SimMissing = @($Simulate -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$DryRun = $SimMissing.Count -gt 0

# ---------------- texts (Indonesian / English) ----------------
$TX = @{
 id = @{
  title = '=== obsidian-bones: persiapan ==='; tierq = 'Tier biaya? 1 = Zero ($0, gratis total)   2 = Normal (~$20/bulan)   3 = Magnum (~$220+/bulan)   [detail: bones/tiers.md]'
  pick = 'Pilih 1, 2 atau 3'; subq = 'Langganan apa yang Anda punya? 1 = Claude Pro/Max  2 = ChatGPT Plus/Pro  3 = Google AI Pro'
  list = 'DAFTAR PERIKSA UNDUHAN (wajib untuk tier Anda)'; opt = 'Opsional'; have = 'sudah ada'; miss = 'BELUM ADA'
  allok = 'Semua yang wajib sudah terpasang. Proyek gim boleh dimulai.'
  howq = 'Pasang yang BELUM ADA dengan cara apa?  1/o = OTOMATIS (disarankan; skrip mengunduh & memasang sendiri)   2/m = MANUAL (saya pandu langkah demi langkah)'
  yes = 'Setiap kali Windows bertanya "Do you want to allow this app to make changes?", klik Yes.'
  switch = 'Jalur bisa ditukar KAPAN SAJA, sepuasnya: ketik o = OTOMATIS atau m = MANUAL di setiap pertanyaan.'
  afterAuto = 'Belum terpasang. m = panduan MANUAL, o = coba OTOMATIS lagi, s = lewati'
  afterMan = 'Enter/c = cek ulang setelah selesai, o = pasang OTOMATIS sekarang, s = lewati'
  inst = 'memasang'; man = 'PANDUAN MANUAL'; done = 'Sudah selesai? Tekan Enter untuk memeriksa ulang (ketik s untuk melewati butir ini)'
  still = 'Masih ada butir wajib yang BELUM ADA:'; again = 'Pilih: 1/o = OTOMATIS   2/m = MANUAL   3 = keluar (jalankan MULAI.cmd lagi nanti)'
  gate = 'Proyek gim belum dimulai karena daftar periksa belum lengkap. Jalankan MULAI.cmd lagi setelah memasang.'
  optq = 'Pasang juga (opsional)?'; noWinget = 'winget (App Installer) belum ada. Microsoft Store akan terbuka pada "App Installer": klik Get/Update, lalu jalankan MULAI.cmd lagi. Atau pilih 2 (MANUAL).'
  ghlogin = 'Login GitHub: kode muncul di bawah, browser terbuka; tempel kode lalu klik Authorize. Belum punya akun? Buat dulu di https://github.com/signup (gratis).'
  zip = 'Folder ini berasal dari Download ZIP. Sekarang kita buat repo gim MILIK ANDA dari template.'
  name = 'Nama repo gim Anda (huruf, angka, tanda hubung)'; priv = 'Jadikan privat? (disarankan sampai demo publik pertama) (y/n)'
  repoFail = 'Repo gagal dibuat/di-clone. Baca logs\setup_log.txt.'; repoAt = 'Repo Anda ada di:'
  fin = 'Selesai. Buka terminal di folder repo, jalankan AI Anda (mis. gemini), lalu ketik: mulai wawancara'
  startq = 'Buka AI pemandu sekarang di jendela baru? AI akan memandu SEMUA langkah berikutnya (y/n)'
  firstmsg = 'mulai wawancara. Pandu saya penuh langkah demi langkah dalam Bahasa Indonesia; saya tidak membaca panduan PDF.'
  started = 'Jendela AI terbuka. Bila diminta login, ikuti petunjuknya; setelah itu cukup jawab pertanyaan AI.'
  openurl = 'Buka (browser terbuka otomatis):'; enter = 'Tekan Enter untuk menutup'; ok = 'berhasil bila'; sim = '[SIMULASI] tidak ada yang dipasang; butir ini pura-pura belum ada:'
 }
 en = @{
  title = '=== obsidian-bones setup ==='; tierq = 'Budget tier? 1 = Zero ($0, fully free)   2 = Normal (~$20/month)   3 = Magnum (~$220+/month)   [details: bones/tiers.md]'
  pick = 'Choose 1, 2 or 3'; subq = 'Which subscription do you have? 1 = Claude Pro/Max  2 = ChatGPT Plus/Pro  3 = Google AI Pro'
  list = 'DOWNLOAD CHECKLIST (required for your tier)'; opt = 'Optional'; have = 'installed'; miss = 'MISSING'
  allok = 'Everything required is installed. The game project may start.'
  howq = 'Install the MISSING items how?  1/o = AUTOMATIC (recommended; the script downloads & installs)   2/m = MANUAL (I guide you step by step)'
  yes = 'Whenever Windows asks "Do you want to allow this app to make changes?", click Yes.'
  switch = 'You can switch ANY TIME, as often as you like: type o = AUTOMATIC or m = MANUAL at every prompt.'
  afterAuto = 'Still missing. m = MANUAL guide, o = try AUTOMATIC again, s = skip'
  afterMan = 'Enter/c = check again when done, o = install AUTOMATICALLY now, s = skip'
  inst = 'installing'; man = 'MANUAL GUIDE'; done = 'Finished? Press Enter to check again (type s to skip this item)'
  still = 'Required items still MISSING:'; again = 'Choose: 1/o = AUTOMATIC   2/m = MANUAL   3 = quit (run MULAI.cmd again later)'
  gate = 'The game project did not start because the checklist is incomplete. Run MULAI.cmd again after installing.'
  optq = 'Also install (optional)?'; noWinget = 'winget (App Installer) is missing. The Microsoft Store opens on "App Installer": click Get/Update, then run MULAI.cmd again. Or choose 2 (MANUAL).'
  ghlogin = 'GitHub login: a code appears below and your browser opens; paste the code and click Authorize. No account? Create one first at https://github.com/signup (free).'
  zip = 'This folder came from Download ZIP. Now we create YOUR game repository from the template.'
  name = 'Name for your game repository (letters, digits, dashes)'; priv = 'Make it private? (recommended until your first public demo) (y/n)'
  repoFail = 'Could not create or clone the repository. Read logs\setup_log.txt.'; repoAt = 'Your repository is in:'
  fin = 'Done. Open a terminal in your repo folder, start your AI (e.g. gemini), then type: start the interview'
  startq = 'Open the AI guide now in a new window? It will guide you through EVERY next step (y/n)'
  firstmsg = 'start the interview. Guide me fully step by step; I will not read the PDF guide.'
  started = 'The AI window is open. If it asks you to sign in, follow it; after that just answer its questions.'
  openurl = 'Open (the browser opens automatically):'; enter = 'Press Enter to close'; ok = 'success when'; sim = '[SIMULATION] nothing is installed; these items pretend to be missing:'
 }
}

function Say([string]$m, [string]$c = 'Gray') { Write-Host $m -ForegroundColor $c }
function AskDef([string]$q, [string]$def) { $a = Read-Host "$q [$def]"; if ([string]::IsNullOrWhiteSpace($a)) { return $def }; return $a.Trim() }
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + (Join-Path $env:APPDATA 'npm') }
function Has([string]$exe) { return [bool](Get-Command $exe -ErrorAction SilentlyContinue) }
function Find-GodotExe {
    if (Has 'godot') { return (Get-Command godot).Source }
    foreach ($dir in @((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'), (Join-Path $env:LOCALAPPDATA 'Programs\Godot'), 'C:\Godot')) {
        if (-not (Test-Path $dir)) { continue }
        $hit = Get-ChildItem -Path $dir -Filter 'Godot_v4*_win64*.exe' -Recurse -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    return $null
}

# ---------------- catalog of tools ----------------
# Test = how we know it is installed; Auto = automatic install; Manual = guide (URL, steps, success-when) per language.
$Tools = [ordered]@{
 git = @{ Label = 'Git'; Test = { Has 'git' }; Auto = @('winget', 'Git.Git'); Url = 'https://git-scm.com/download/win'
   id = @('Klik "Click here to download" (64-bit Git for Windows Setup).', 'Buka berkas yang terunduh, klik Next terus sampai Install, lalu Finish.'); en = @('Click "Click here to download" (64-bit Git for Windows Setup).', 'Open the downloaded file, click Next until Install, then Finish.') }
 gh = @{ Label = 'GitHub CLI (gh)'; Test = { Has 'gh' }; Auto = @('winget', 'GitHub.cli'); Url = 'https://cli.github.com'
   id = @('Klik tombol "Download for Windows".', 'Buka berkas .msi yang terunduh, klik Next sampai Install, lalu Finish.'); en = @('Click "Download for Windows".', 'Open the downloaded .msi, click Next until Install, then Finish.') }
 pwsh = @{ Label = 'PowerShell 7'; Test = { Has 'pwsh' }; Auto = @('winget', 'Microsoft.PowerShell'); Url = 'https://aka.ms/powershell-release?tag=stable'
   id = @('Di bagian Assets, klik berkas yang berakhiran "-win-x64.msi".', 'Buka berkas itu, klik Next sampai Install, lalu Finish.'); en = @('Under Assets, click the file ending in "-win-x64.msi".', 'Open it, click Next until Install, then Finish.') }
 uv = @{ Label = 'uv (menjalankan MCP Python)'; Test = { Has 'uv' }; Auto = @('winget', 'astral-sh.uv'); Url = 'https://docs.astral.sh/uv/getting-started/installation/'
   id = @('Buka Start, ketik PowerShell, buka.', 'Salin-tempel perintah ini lalu Enter:  powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"'); en = @('Open Start, type PowerShell, open it.', 'Paste this command and press Enter:  powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"') }
 node = @{ Label = 'Node.js LTS'; Test = { Has 'node' }; Auto = @('winget', 'OpenJS.NodeJS.LTS'); Url = 'https://nodejs.org/en/download'
   id = @('Klik "Windows Installer (.msi)" versi LTS.', 'Buka berkas itu, klik Next sampai Install, lalu Finish.'); en = @('Click "Windows Installer (.msi)" for the LTS version.', 'Open it, click Next until Install, then Finish.') }
 godot = @{ Label = 'Godot 4.8'; Test = { [bool](Find-GodotExe) }; Auto = @('winget', 'GodotEngine.GodotEngine'); Url = 'https://godotengine.org/download/windows/'
   id = @('Klik tombol "Godot Engine" (BUKAN versi .NET).', ('Ekstrak zip-nya ke folder: ' + (Join-Path $env:LOCALAPPDATA 'Programs\Godot'))); en = @('Click "Godot Engine" (NOT the .NET version).', ('Extract the zip into: ' + (Join-Path $env:LOCALAPPDATA 'Programs\Godot'))) }
 gemini = @{ Label = 'Gemini CLI'; Test = { Has 'gemini' }; Auto = @('npm', '@google/gemini-cli'); Url = 'https://geminicli.com/docs/get-started/installation/'
   id = @('Pastikan Node.js sudah tercentang.', 'Buka PowerShell, ketik:  npm install -g @google/gemini-cli   lalu Enter.'); en = @('Make sure Node.js is ticked.', 'Open PowerShell and type:  npm install -g @google/gemini-cli   then Enter.') }
 copilot = @{ Label = 'GitHub Copilot CLI'; Test = { (Has 'copilot') -and -not ((copilot --version 2>&1 | Out-String) -match 'not found') }; Auto = @('winget', 'GitHub.Copilot'); Url = 'https://docs.github.com/en/copilot/how-tos/copilot-cli'
   id = @('Pastikan Node.js sudah tercentang.', 'Buka PowerShell, ketik:  npm install -g @github/copilot   lalu Enter.'); en = @('Make sure Node.js is ticked.', 'Open PowerShell and type:  npm install -g @github/copilot   then Enter.') }
 claude = @{ Label = 'Claude Code CLI'; Test = { Has 'claude' }; Auto = @('winget', 'Anthropic.ClaudeCode'); Url = 'https://code.claude.com/docs/en/setup'
   id = @('Ikuti bagian "Windows" di halaman itu (pemasang resmi).', 'Tutup lalu buka lagi terminal.'); en = @('Follow the "Windows" section on that page (official installer).', 'Close and reopen the terminal.') }
 codex = @{ Label = 'Codex CLI'; Test = { Has 'codex' }; Auto = @('winget', 'OpenAI.Codex'); Url = 'https://learn.chatgpt.com/docs/windows'
   id = @('Ikuti langkah pemasangan Codex untuk Windows di halaman itu.', 'Tutup lalu buka lagi terminal.'); en = @('Follow the Codex install steps for Windows on that page.', 'Close and reopen the terminal.') }
 desktop = @{ Label = 'Claude Desktop'; Test = { Test-Path (Join-Path $env:LOCALAPPDATA 'AnthropicClaude') }; Auto = @('winget', 'Anthropic.Claude'); Url = 'https://claude.ai/download'
   id = @('Klik "Download for Windows", buka berkasnya, ikuti petunjuk.'); en = @('Click "Download for Windows", open the file, follow the steps.') }
 vscode = @{ Label = 'VS Code'; Test = { Has 'code' }; Auto = @('winget', 'Microsoft.VisualStudioCode'); Url = 'https://code.visualstudio.com/download'
   id = @('Klik "Windows", buka berkasnya, Next sampai Install.'); en = @('Click "Windows", open the file, Next until Install.') }
 blender = @{ Label = 'Blender'; Test = { (Has 'blender') -or (Test-Path 'C:\Program Files\Blender Foundation') }; Auto = @('winget', 'BlenderFoundation.Blender'); Url = 'https://www.blender.org/download/'
   id = @('Klik "Download Blender", buka berkasnya, Next sampai Install.'); en = @('Click "Download Blender", open the file, Next until Install.') }
}

function Test-Tool([string]$k) { if ($SimMissing -contains $k) { return $false }; try { return [bool](& $Tools[$k].Test) } catch { return $false } }

function Show-Checklist([string[]]$req, [string[]]$opt) {
    Say ''; Say $T.list 'Cyan'
    $missing = @()
    foreach ($k in $req) {
        if (Test-Tool $k) { Say ("  [x] {0,-30} {1}" -f $Tools[$k].Label, $T.have) 'Green' }
        else { Say ("  [ ] {0,-30} {1}" -f $Tools[$k].Label, $T.miss) 'Yellow'; $missing += $k }
    }
    if ($opt.Count -gt 0) {
        Say ("  {0}:" -f $T.opt) 'DarkGray'
        foreach ($k in $opt) { $mark = if (Test-Tool $k) { 'x' } else { ' ' }; Say ("  [{0}] {1}" -f $mark, $Tools[$k].Label) 'DarkGray' }
    }
    return , $missing
}

function Install-Auto([string]$k) {
    $tool = $Tools[$k]; Say ("  -> {0} {1} ..." -f $T.inst, $tool.Label) 'Cyan'
    if ($DryRun) { Say "     (simulasi: $($tool.Auto -join ' '))" 'DarkGray'; return }
    if ($tool.Auto[0] -eq 'winget') {
        if (-not (Has 'winget')) { Say $T.noWinget 'Yellow'; Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1'; return }
        winget install --id $tool.Auto[1] -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Host
    } else {
        Refresh-Path
        if (Has 'npm') { npm install -g $tool.Auto[1] | Out-Host } else { Say '     npm belum ada: pasang Node.js dulu / install Node.js first' 'Yellow' }
    }
    Refresh-Path
}

function Show-Manual([string]$k) {
    $tool = $Tools[$k]
    Say ''; Say ("  {0}: {1}" -f $T.man, $tool.Label) 'Cyan'
    Say ("  1. {0} {1}" -f $T.openurl, $tool.Url)
    $n = 2; foreach ($s in $tool[$Lang]) { Say ("  {0}. {1}" -f $n, $s); $n++ }
    Say ("  {0}. {1}" -f $n, $T.yes)
    Say ("  -> {0}: [x] {1}" -f $T.ok, $tool.Label) 'Green'
    if (-not $DryRun) { try { Start-Process $tool.Url } catch { } }
}

# One missing item. The owner can switch AUTOMATIC <-> MANUAL at every prompt, as often as they like;
# the last choice becomes the mode for the next items too ($script:Mode).
function Resolve-Item([string]$k) {
    $tries = 0
    while ($tries -lt 8) {
        $tries++
        if ($script:Mode -eq 'auto') {
            Install-Auto $k
            if ($DryRun -or (Test-Tool $k)) { return }
            Say ("  [ ] {0} {1}" -f $Tools[$k].Label, $T.miss) 'Yellow'
            $a = AskDef $T.afterAuto 'm'
        } else {
            Show-Manual $k
            $a = AskDef $T.afterMan 'c'
            if ($a -match '^[cC]$') { Refresh-Path; if ($DryRun -or (Test-Tool $k)) { return }; Say ("  [ ] {0} {1}" -f $Tools[$k].Label, $T.miss) 'Yellow'; continue }
        }
        if ($a -match '^[oOaA]') { $script:Mode = 'auto' }
        elseif ($a -match '^[mM]') { $script:Mode = 'manual' }
        elseif ($a -match '^[sS]') { return }
    }
}

# ---------------- 1) language + tier ----------------
$Lang = if ((AskDef 'Bahasa / Language? 1 = Bahasa Indonesia  2 = English' '1') -eq '2') { 'en' } else { 'id' }
$T = $TX[$Lang]
Say $T.title 'Green'
if ($DryRun) { Say ("{0} {1}" -f $T.sim, ($SimMissing -join ', ')) 'Magenta' }
Say ''; Say $T.tierq
$tier = AskDef $T.pick '1'; if ($tier -notmatch '^[123]$') { $tier = '1' }

$req = @('git', 'gh', 'pwsh', 'uv', 'node', 'godot')
$opt = @('vscode', 'blender')
switch ($tier) {
    '1' { $req += @('gemini', 'copilot') }
    '2' {
        $sub = AskDef $T.subq '1'
        if ($sub -eq '2') { $req += @('codex', 'gemini') } elseif ($sub -eq '3') { $req += @('gemini', 'copilot') } else { $req += @('claude', 'gemini') }
        $opt = @('desktop') + $opt
    }
    '3' { $req += @('claude', 'codex', 'gemini'); $opt = @('desktop', 'copilot') + $opt }
}

# ---------------- 2-4) checklist, install, gate ----------------
$missing = Show-Checklist $req $opt
$script:Mode = $null; $round = 0
while ($missing.Count -gt 0) {
    $round++; if ($round -gt 6) { Say $T.gate 'Red'; try { Stop-Transcript | Out-Null } catch { }; exit 1 }
    if ($null -eq $script:Mode) {
        $h = AskDef $T.howq '1'
        if ($h -match '^(2|[mM])') { $script:Mode = 'manual' } elseif ($h -match '^(1|[oOaA])') { $script:Mode = 'auto' } else { Say $T.gate 'Red'; try { Stop-Transcript | Out-Null } catch { }; exit 1 }
        Say $T.switch 'DarkGray'
    }
    if ($script:Mode -eq 'auto') { Say $T.yes 'DarkGray' }
    foreach ($k in $missing) { Resolve-Item $k }
    if ($DryRun) { $SimMissing = @() }   # simulation: pretend the install worked so the gate can be seen opening
    $missing = Show-Checklist $req $opt
    if ($missing.Count -gt 0) {
        Say $T.still 'Yellow'
        $h = AskDef $T.again '2'
        if ($h -match '^(1|[oOaA])') { $script:Mode = 'auto' } elseif ($h -match '^(2|[mM])') { $script:Mode = 'manual' } else { Say $T.gate 'Red'; Read-Host $T.enter; try { Stop-Transcript | Out-Null } catch { }; exit 1 }
    }
}
Say $T.allok 'Green'
foreach ($k in $opt) { if (-not (Test-Tool $k)) { if ((AskDef ("{0} {1} (y/n)" -f $T.optq, $Tools[$k].Label) 'n') -match '^[yY]') { Install-Auto $k } } }
$g = Find-GodotExe
if ($g -and -not $DryRun) { [Environment]::SetEnvironmentVariable('GODOT', $g, 'User'); $env:GODOT = $g }
if ($DryRun) { Say 'SIMULASI SELESAI / SIMULATION DONE (GitHub login & repo creation skipped)' 'Magenta'; try { Stop-Transcript | Out-Null } catch { }; exit 0 }

# ---------------- 5) GitHub login, repo, init ----------------
gh auth status *> $null
if ($LASTEXITCODE -ne 0) { Say ''; Say $T.ghlogin 'Cyan'; gh auth login --hostname github.com --git-protocol https --web }

$work = $Root
if (-not (Test-Path (Join-Path $Root '.git'))) {
    Say ''; Say $T.zip 'Cyan'
    $name = AskDef $T.name 'my-game'
    $vis = if ((AskDef $T.priv 'y') -match '^[yY]') { '--private' } else { '--public' }
    $parent = Split-Path -Parent $Root
    Push-Location $parent
    gh repo create $name --template MRaziqSY/obsidian-bones $vis --clone | Out-Host
    Pop-Location
    $work = Join-Path $parent $name
    if (-not (Test-Path (Join-Path $work '.git'))) { Say $T.repoFail 'Red'; Read-Host $T.enter; exit 1 }
    Say ("{0} {1}" -f $T.repoAt, $work) 'Green'
}
$ps = if (Has 'pwsh') { 'pwsh' } else { 'powershell' }
Push-Location $work
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $work 'scripts\bones.ps1') init
Pop-Location
# ---------------- 6) start the AI guide (the owner does not need to read any guide) ----------------
$pref = @('claude', 'codex', 'gemini', 'copilot'); if ($tier -eq '1') { $pref = @('gemini', 'copilot') }
$cli = $pref | Where-Object { $req -contains $_ -and (Has $_) } | Select-Object -First 1
if ($cli -and ((AskDef $T.startq 'y') -match '^[yY]')) {
    $first = $T.firstmsg
    $arg = switch ($cli) { 'gemini' { "-i `"$first`"" } 'copilot' { "-i `"$first`"" } default { "`"$first`"" } }
    Start-Process $ps -ArgumentList '-NoExit', '-Command', "Set-Location -LiteralPath '$work'; $cli $arg"
    Say $T.started 'Green'
} else { Say ''; Say $T.fin 'Green' }
try { Stop-Transcript | Out-Null } catch { }
