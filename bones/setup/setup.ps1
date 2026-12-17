# obsidian-bones MULAI / START for Windows 10/11 (Windows PowerShell 5.1 or PowerShell 7). ASCII only.
# New project:  1) language + tier + engine (Godot / Roblox)  2) download checklist (automatic or manual, switch any time)  3) GitHub + AI sign-in, each AI must answer "OK"
#               4) short interview incl. the core loop (no AI quota, resumable)  5) your own repo in %USERPROFILE%\Games, profile, Issue #1, Desktop shortcut, AI guide opens
# Existing project (run MULAI inside your game repo): continue / change tier or subscription / check tools / update the kit.
# Tests:  setup.ps1 -Simulate all -Answers scripts\tests\setup_answers_id.txt -OutDir <folder>   (installs nothing, signs in nowhere)
param([string]$Simulate = '', [string]$Answers = '', [string]$OutDir = '', [switch]$Change, [string]$Lang = '')
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $Here '..\..\scripts\lib\common.ps1')
$Root = $script:Root
$LogDir = Join-Path $Root 'logs'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
try { Start-Transcript -Path (Join-Path $LogDir 'setup_log.txt') -Append | Out-Null } catch { }
$V = (Read-Utf8File (Join-Path $Root 'bones\vendors.json')) | ConvertFrom-Json
$KitVersion = (Read-Utf8File (Join-Path $Root 'bones\KIT_VERSION')).Trim()
$SimMissing = @($Simulate -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$DryRun = $SimMissing.Count -gt 0
if ($SimMissing -contains 'all') { $SimMissing = @(@($V.base) + @($V.tools.PSObject.Properties.Name) | Select-Object -Unique) }

# ---------------- answers: keyboard, or a file (tests / CI) ----------------
$script:AnsQ = $null
if ($Answers) {
    $script:AnsQ = New-Object System.Collections.Queue
    foreach ($l in ((Read-Utf8File $Answers) -split "`n")) { $l = $l.TrimEnd("`r"); if ($l.StartsWith('#')) { continue }; $script:AnsQ.Enqueue($l) }
}
function Ask([string]$q, [string]$def) {
    if ($null -ne $script:AnsQ) {
        $a = ''; if ($script:AnsQ.Count -gt 0) { $a = [string]$script:AnsQ.Dequeue() }
        Write-Host "$q [$def] > $a"
    } else { $a = Read-Host "$q [$def]"; Write-Host "  > $a" -ForegroundColor DarkGray }   # Read-Host input is not in the transcript
    if ([string]::IsNullOrWhiteSpace($a)) { return $def }
    return $a.Trim()
}
function Say([string]$m, [string]$c = 'Gray') { Write-Host $m -ForegroundColor $c }
function Step([string]$m) { Say ''; Say ('=' * 70) 'DarkCyan'; Say $m 'Cyan'; Say ('=' * 70) 'DarkCyan' }
function Pause-End { if ($null -eq $script:AnsQ) { Read-Host $T.enter | Out-Null } }
function Stop-Setup([int]$code) { try { Stop-Transcript | Out-Null } catch { }; exit $code }

# ---------------- texts ----------------
$TX = @{
 id = @{
  title = 'obsidian-bones - MULAI'; steps = 'Langkahnya: 1 pilih tier  2 pasang alat  3 login  4 wawancara singkat  5 proyek dibuat dan AI pemandu terbuka. Sekitar 20-60 menit (tergantung internet).'
  s1 = 'LANGKAH 1/5 - Tier biaya dan engine'; s2 = 'LANGKAH 2/5 - Daftar periksa unduhan'; s3 = 'LANGKAH 3/5 - Login (GitHub dan AI)'; s4 = 'LANGKAH 4/5 - Wawancara singkat (tanpa memakai kuota AI)'; s5 = 'LANGKAH 5/5 - Membuat proyek gim Anda'
  tierq = 'Tier?  1 = Normal (satu langganan AI, sekitar $20/bulan) - disarankan   2 = Magnum (Claude Max + ChatGPT Pro, sekitar $220+/bulan)'
  tiernote = 'Kenapa tidak ada tier gratis: kuota AI gratis sekarang terlalu kecil untuk membuat gim (bisa habis di tengah wawancara).'
  magq = 'Aplikasi utama (tempat Anda mengobrol dengan AI)?  1 = Claude Desktop   2 = ChatGPT (Codex)  - bisa ditukar kapan saja lewat MULAI -> 2'
  engq = 'Engine (alat pembuat gim)?  1 = Godot 4.8 (gratis, 2D/3D, gim untuk PC dan web)   2 = Roblox (Roblox Studio, 3D, dimainkan di Roblox)'
  robloxnote = 'Roblox: Anda butuh akun Roblox (gratis). Gim diuji dulu oleh maks. 10 penguji awal (mode Playtest), lalu rilis Public (16+).'
  pick = 'Pilih nomor'; subq = 'Langganan AI apa yang Anda pakai?  1 = Claude Pro/Max (disarankan)  2 = ChatGPT Plus/Pro  3 = Google AI Pro  4 = belum punya'
  nosub = 'Tanpa langganan, AI pemandu tidak bisa bekerja. Halaman langganan Claude Pro dibuka di browser. Anda boleh lanjut memasang alat dulu; login Claude nanti setelah berlangganan.'
  team = 'Tim AI Anda'; main = 'pekerja utama'; rev = 'peninjau (vendor lain, gratis)'
  list = 'DAFTAR PERIKSA UNDUHAN (wajib untuk tier Anda)'; opt = 'Opsional'; have = 'sudah ada'; miss = 'BELUM ADA'
  allok = 'Semua yang wajib sudah terpasang.'
  howq = 'Pasang yang BELUM ADA dengan cara apa?  1/o = OTOMATIS (disarankan)   2/m = MANUAL (saya pandu langkah demi langkah)'
  yes = 'Setiap kali Windows bertanya "Do you want to allow this app to make changes?", klik Yes.'
  switch = 'Jalur bisa ditukar KAPAN SAJA, sepuasnya: ketik o = OTOMATIS atau m = MANUAL di setiap pertanyaan.'
  afterAuto = 'Belum terpasang. m = panduan MANUAL, o = coba OTOMATIS lagi, s = lewati'
  afterMan = 'Enter/c = cek ulang setelah selesai, o = pasang OTOMATIS sekarang, s = lewati'
  inst = 'memasang'; man = 'PANDUAN MANUAL'; still = 'Masih ada butir wajib yang BELUM ADA:'
  again = 'Pilih: 1/o = OTOMATIS   2/m = MANUAL   3 = keluar (jalankan MULAI.cmd lagi nanti)'
  gate = 'Proyek gim belum dimulai karena daftar periksa belum lengkap. Jalankan MULAI.cmd lagi setelah memasang; yang sudah terpasang tidak diulang.'
  optq = 'Pasang juga (opsional)?'; noWinget = 'winget (App Installer) belum ada. Microsoft Store terbuka pada "App Installer": klik Get/Update, lalu jalankan MULAI.cmd lagi. Atau pilih m (MANUAL).'
  oldq = 'sudah tidak bisa dipakai. Hapus dari komputer ini? (y/n)'
  ghlogin = 'LOGIN GITHUB. Kode 8 huruf (contoh ABCD-1234) muncul di bawah dan SUDAH DISALIN. Tekan Enter -> browser terbuka -> klik kotak kode, tekan Ctrl+V -> Continue -> Authorize. Belum punya akun? Buat dulu di https://github.com/signup (gratis).'
  gitid = 'Identitas Git diatur dengan email samaran GitHub (noreply), jadi email asli Anda tidak pernah masuk ke repo.'
  ailogin = 'Login {0} memakai {1}. Browser akan terbuka; selesaikan login di sana, lalu kembali ke jendela ini.'
  cplogin = 'Copilot terbuka di jendela ini: ketik /login lalu Enter, ikuti langkahnya, lalu ketik /exit.'
  smoke = 'menguji: {0} diminta menjawab "OK" ...'; smokeok = '{0} menjawab. Siap dipakai.'
  smokebad = '{0} belum menjawab (belum login, belum berlangganan, atau kuota habis).'
  retry = 'Enter = login dan uji lagi, s = lewati'
  skiprev = 'Dilewati: tinjauan PR akan memakai AI utama dalam sesi baru (tetap aman, hanya kurang beragam).'
  skipmain = 'Dilewati: AI pemandu belum bisa dipakai. Setelah login/berlangganan, jalankan MULAI.cmd lagi (pilih 3).'
  resume = 'Wawancara sebelumnya berhenti di pertanyaan {0}. Lanjutkan dari situ? (y = lanjut, n = ulang dari awal)'
  q_name = 'Nama yang tampil sebagai pembuat gim (boleh nama samaran)'
  q_pitch = 'Ide gim Anda dalam satu kalimat, misalnya: Kamu adalah penjaga mercusuar yang harus menyalakan pantai sebelum badai. (Belum ada ide? tekan Enter; AI akan membantu.)'
  q_dim = 'Gim 2D atau 3D?  1 = 2D (paling mudah untuk gim pertama)   2 = 3D'
  q_genre = 'Jenis gim? Ketik nomor (boleh dua, mis. 1,3)'
  q_loop = 'LOOP INTI: apa yang pemain lakukan BERULANG kira-kira tiap 30 detik? (mis. menangkap ikan lalu menjualnya) Belum tahu? Enter.'
  q_fun = 'Kenapa itu seru? (satu kalimat; belum tahu? Enter)'
  q_back = 'Kenapa pemain mau KEMBALI besok? (mis. ikan langka baru, kalahkan skor teman; belum tahu? Enter)'
  q_plat = 'Dimainkan di mana?  1 = Windows   2 = Windows + Web (teman bisa mencoba di browser)   3 = Windows + Linux + Web'
  q_hours = 'Berapa jam per minggu Anda bisa mengerjakan gim ini?'
  q_weeks = 'Versi pertama yang bisa dimainkan ditargetkan berapa minggu lagi?'
  q_exp = 'Pengalaman dengan Git dan kode?  1 = belum pernah   2 = sedikit   3 = banyak'
  q_assets = 'Gambar dan suara dari mana?  1 = campuran (paket gratis CC0 + AI + buatan sendiri)   2 = buatan sendiri   3 = AI'
  q_mode = 'Cara kerja AI?  1 = OTOMATIS (AI mengerjakan, Anda menyetujui)   2 = MANUAL (AI menjelaskan, Anda yang mengerjakan)  - bisa ditukar kapan saja'
  q_forbid = 'Kata yang TIDAK BOLEH muncul di publik (nama asli, nomor induk, sekolah, alamat), pisahkan dengan koma. Disimpan privat. Boleh kosong'
  q_priv = 'Repo gim dibuat privat? (disarankan sampai demo publik pertama) (y/n)'
  q_repo = 'Nama proyek/folder gim (huruf kecil, angka, tanda hubung)'
  loopfirst = 'Urutan kerja: LOOP DULU. AI membuat 2-3 prototipe abu-abu dari loop ini, Anda dan penguji mencobanya, baru setelah loop terbukti seru dibuat sistem (simpan, toko, progres, cerita panjang).'
  projects = 'Proyek gim yang sudah ada di komputer ini:'
  projq = 'Pilih:  angka = lanjutkan proyek itu (buka AI pemandu)   u + angka (mis. u1) = update kit proyek itu   b = buat proyek BARU'
  expect = 'Target realistis gim pertama: 1 mekanik inti, 1 level atau arena, bisa menang dan kalah, menu sederhana. Dengan {0} jam/minggu, versi pertama yang bisa dimainkan sekitar {1} minggu lagi. Setelah itu baru diperbesar.'
  taken = 'Nama itu sudah dipakai di GitHub atau di folder Games. Pilih nama lain.'
  creating = 'Membuat repo GitHub milik Anda dari template ...'; repoFail = 'Repo gagal dibuat. Baca logs\setup_log.txt, lalu jalankan MULAI.cmd lagi (jawaban wawancara tersimpan).'
  shortcut = 'Shortcut Desktop dibuat'; zipnote = 'Folder kit ini boleh dibiarkan (dipakai lagi oleh berkas mulai berikutnya). Proyek Anda ada di:'
  done1 = 'SELESAI. Proyek gim Anda:'; done2 = 'Besok dan seterusnya: klik dua kali shortcut "{0}" di Desktop (atau LANJUT.cmd di folder proyek). AI langsung memandu dari posisi terakhir.'
  startq = 'Buka AI pemandu sekarang? (y/n)'; started = 'AI pemandu terbuka di jendela baru. Cukup ikuti dan jawab pertanyaannya.'
  menu = 'Proyek ini sudah disiapkan. Pilih:  1 = lanjutkan (buka AI pemandu)  2 = ganti tier / langganan  3 = periksa dan pasang alat yang kurang  4 = update kit ke versi terbaru  5 = keluar'
  found = 'Proyek dari MULAI sebelumnya sudah ada di: {0}. Buka AI pemandunya sekarang? (y/n)'
  chdone = 'Tier/langganan diganti dan disimpan. AI pemandu memakai tim baru mulai sesi berikutnya.'
  enter = 'Tekan Enter untuk menutup'; openurl = 'Buka (browser terbuka otomatis):'; ok = 'berhasil bila'
  sim = '[SIMULASI] tidak ada yang dipasang atau login; butir ini pura-pura belum ada:'
 }
 en = @{
  title = 'obsidian-bones - START'; steps = 'Steps: 1 pick a tier  2 install tools  3 sign in  4 short interview  5 your project is created and the AI guide opens. About 20-60 minutes (depends on your internet).'
  s1 = 'STEP 1/5 - Budget tier and engine'; s2 = 'STEP 2/5 - Download checklist'; s3 = 'STEP 3/5 - Sign in (GitHub and AI)'; s4 = 'STEP 4/5 - Short interview (uses no AI quota)'; s5 = 'STEP 5/5 - Creating your game project'
  tierq = 'Tier?  1 = Normal (one AI subscription, about $20/month) - recommended   2 = Magnum (Claude Max + ChatGPT Pro, about $220+/month)'
  tiernote = 'Why there is no free tier: free AI quotas are now too small to build a game (they can run out during the interview).'
  magq = 'Main app (where you talk to the AI)?  1 = Claude Desktop   2 = ChatGPT (Codex)  - switch any time with START -> 2'
  engq = 'Engine (the game-making tool)?  1 = Godot 4.8 (free, 2D/3D, games for PC and web)   2 = Roblox (Roblox Studio, 3D, played on Roblox)'
  robloxnote = 'Roblox: you need a (free) Roblox account. The game is first tried by up to 10 early testers (Playtest mode), then released Public (16+).'
  pick = 'Choose a number'; subq = 'Which AI subscription do you use?  1 = Claude Pro/Max (recommended)  2 = ChatGPT Plus/Pro  3 = Google AI Pro  4 = none yet'
  nosub = 'Without a subscription the AI guide cannot work. The Claude Pro page opens in your browser. You may install the tools first and sign in to Claude after subscribing.'
  team = 'Your AI team'; main = 'main worker'; rev = 'reviewer (other vendor, free)'
  list = 'DOWNLOAD CHECKLIST (required for your tier)'; opt = 'Optional'; have = 'installed'; miss = 'MISSING'
  allok = 'Everything required is installed.'
  howq = 'Install the MISSING items how?  1/o = AUTOMATIC (recommended)   2/m = MANUAL (I guide you step by step)'
  yes = 'Whenever Windows asks "Do you want to allow this app to make changes?", click Yes.'
  switch = 'You can switch ANY TIME, as often as you like: type o = AUTOMATIC or m = MANUAL at every prompt.'
  afterAuto = 'Still missing. m = MANUAL guide, o = try AUTOMATIC again, s = skip'
  afterMan = 'Enter/c = check again when done, o = install AUTOMATICALLY now, s = skip'
  inst = 'installing'; man = 'MANUAL GUIDE'; still = 'Required items still MISSING:'
  again = 'Choose: 1/o = AUTOMATIC   2/m = MANUAL   3 = quit (run START.cmd again later)'
  gate = 'The game project did not start because the checklist is incomplete. Run START.cmd again after installing; installed items are not repeated.'
  optq = 'Also install (optional)?'; noWinget = 'winget (App Installer) is missing. The Microsoft Store opens on "App Installer": click Get/Update, then run START.cmd again. Or choose m (MANUAL).'
  oldq = 'no longer works. Remove it from this computer? (y/n)'
  ghlogin = 'GITHUB SIGN-IN. An 8-letter code (like ABCD-1234) appears below and is ALREADY COPIED. Press Enter -> your browser opens -> click the code box, press Ctrl+V -> Continue -> Authorize. No account? Create one at https://github.com/signup (free).'
  gitid = 'Git identity set with your GitHub private (noreply) e-mail, so your real e-mail never enters the repo.'
  ailogin = 'Sign in to {0} with {1}. Your browser opens; finish there, then come back to this window.'
  cplogin = 'Copilot opens in this window: type /login and Enter, follow the steps, then type /exit.'
  smoke = 'testing: asking {0} to answer "OK" ...'; smokeok = '{0} answered. Ready.'
  smokebad = '{0} did not answer (not signed in, no subscription, or quota used up).'
  retry = 'Enter = sign in and test again, s = skip'
  skiprev = 'Skipped: PR reviews will use the main AI in a fresh session (still safe, just less diverse).'
  skipmain = 'Skipped: the AI guide cannot work yet. After signing in / subscribing, run START.cmd again (choose 3).'
  resume = 'The previous interview stopped at question {0}. Continue from there? (y = continue, n = start over)'
  q_name = 'Name shown as the game author (a nickname is fine)'
  q_pitch = 'Your game idea in one sentence, e.g.: You are a lighthouse keeper who must relight the coast before the storm. (No idea yet? press Enter; the AI will help.)'
  q_dim = '2D or 3D game?  1 = 2D (easiest for a first game)   2 = 3D'
  q_genre = 'Kind of game? Type a number (up to two, e.g. 1,3)'
  q_loop = 'CORE LOOP: what does the player do AGAIN AND AGAIN, about every 30 seconds? (e.g. catch a fish, then sell it) Not sure yet? Enter.'
  q_fun = 'Why is that fun? (one sentence; not sure? Enter)'
  q_back = 'Why would a player COME BACK tomorrow? (e.g. a new rare fish, beat a friend''s score; not sure? Enter)'
  q_plat = 'Where will it run?  1 = Windows   2 = Windows + Web (friends can try it in a browser)   3 = Windows + Linux + Web'
  q_hours = 'How many hours per week can you work on this game?'
  q_weeks = 'In how many weeks should the first playable version be ready?'
  q_exp = 'Experience with Git and code?  1 = none   2 = some   3 = a lot'
  q_assets = 'Where do images and sounds come from?  1 = mixed (free CC0 packs + AI + your own)   2 = your own   3 = AI'
  q_mode = 'How should the AI work?  1 = AUTOMATIC (the AI does it, you approve)   2 = MANUAL (the AI explains, you do it)  - switch any time'
  q_forbid = 'Words that must NEVER appear in public (real name, ID numbers, school, address), comma-separated. Stored privately. May be empty'
  q_priv = 'Make the game repository private? (recommended until your first public demo) (y/n)'
  q_repo = 'Project/folder name (lowercase letters, digits, dashes)'
  loopfirst = 'Order of work: LOOP FIRST. The AI builds 2-3 gray-box prototypes of this loop, you and testers try them, and only when the loop is proven fun come systems (saving, shop, progression, long story).'
  projects = 'Game projects already on this computer:'
  projq = 'Choose:  a number = continue that project (open the AI guide)   u + number (e.g. u1) = update that project''s kit   n = start a NEW project'
  expect = 'Realistic first game: 1 core mechanic, 1 level or arena, you can win and lose, a simple menu. With {0} h/week the first playable version is about {1} weeks away. Grow it after that.'
  taken = 'That name is already used on GitHub or in your Games folder. Choose another.'
  creating = 'Creating YOUR GitHub repository from the template ...'; repoFail = 'Could not create the repository. Read logs\setup_log.txt, then run START.cmd again (your interview answers are saved).'
  shortcut = 'Desktop shortcut created'; zipnote = 'You may keep this kit folder (the start file reuses it next time). Your project is in:'
  done1 = 'DONE. Your game project:'; done2 = 'From tomorrow on: double-click the "{0}" shortcut on your Desktop (or CONTINUE.cmd in the project folder). The AI guides you from where you stopped.'
  startq = 'Open the AI guide now? (y/n)'; started = 'The AI guide opened in a new window. Just follow it and answer its questions.'
  menu = 'This project is already set up. Choose:  1 = continue (open the AI guide)  2 = change tier / subscription  3 = check and install missing tools  4 = update the kit  5 = quit'
  found = 'A project from an earlier START run exists in: {0}. Open its AI guide now? (y/n)'
  chdone = 'Tier/subscription changed and saved. The AI guide uses the new team from its next session.'
  enter = 'Press Enter to close'; openurl = 'Open (the browser opens automatically):'; ok = 'success when'
  sim = '[SIMULATION] nothing is installed or signed in; these items pretend to be missing:'
 }
}

# ---------------- tools ----------------
function Has([string]$exe) { return [bool](Get-Command $exe -ErrorAction SilentlyContinue) }
function Refresh-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + (Join-Path $env:APPDATA 'npm')
}
function Add-UserPath([string]$dir) {
    $dir = [Environment]::ExpandEnvironmentVariables($dir)
    if (-not (Test-Path $dir)) { return }
    $u = [Environment]::GetEnvironmentVariable('Path', 'User'); if ($null -eq $u) { $u = '' }
    if (($u -split ';') -notcontains $dir) { [Environment]::SetEnvironmentVariable('Path', ($u.TrimEnd(';') + ';' + $dir).TrimStart(';'), 'User') }
    Refresh-Path
}
function Tool($k) { return $V.tools.$k }
function Find-StartApp([string]$name) {
    try { return (Get-StartApps -ErrorAction Stop | Where-Object { $_.Name -eq $name -or $_.Name -like "$name *" } | Select-Object -First 1) } catch { return $null }
}
function Find-Exe([string]$k) {
    if ($k -eq 'godot') { return Find-Godot }
    $t = Tool $k
    if ($t.app) {
        foreach ($p in @($t.paths | Where-Object { $_ })) { $x = [Environment]::ExpandEnvironmentVariables($p); if (Test-Path $x) { return $x } }
        $sa = Find-StartApp $t.startmenu; if ($sa) { return "shell:AppsFolder\$($sa.AppID)" }
        return $null
    }
    $c = Get-Command $t.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @($t.paths | Where-Object { $_ })) { $x = [Environment]::ExpandEnvironmentVariables($p); if (Test-Path $x) { return $x } }
    return $null
}
function Test-Tool([string]$k) {
    if ($script:SimInstalled) { return $true }
    if ($SimMissing -contains $k) { return $false }
    $exe = Find-Exe $k
    if (-not $exe) { return $false }
    if ($k -eq 'copilot') { $o = (& $exe --version 2>&1 | Out-String); return -not ($o -match 'not found') }
    return $true
}

function Show-Checklist([string[]]$req, [string[]]$opt) {
    Say ''; Say $T.list 'Cyan'
    $missing = @()
    foreach ($k in $req) {
        if (Test-Tool $k) { Say ("  [x] {0,-32} {1}" -f (Tool $k).label, $T.have) 'Green' }
        else { Say ("  [ ] {0,-32} {1}" -f (Tool $k).label, $T.miss) 'Yellow'; $missing += $k }
    }
    if ($opt.Count -gt 0) {
        Say ("  {0}:" -f $T.opt) 'DarkGray'
        foreach ($k in $opt) { $mark = ' '; if (Test-Tool $k) { $mark = 'x' }; Say ("  [{0}] {1}" -f $mark, (Tool $k).label) 'DarkGray' }
    }
    return , $missing
}

function Install-Auto([string]$k) {
    $t = Tool $k; Say ("  -> {0} {1} ..." -f $T.inst, $t.label) 'Cyan'
    if ($DryRun) { Say ("     (simulasi/simulation: {0} {1})" -f $t.auto.type, $t.auto.id) 'DarkGray'; return }
    switch ($t.auto.type) {
        'winget' {
            if (-not (Has 'winget')) { Say $T.noWinget 'Yellow'; Start-Process 'ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1'; return }
            $src = @(); if ($t.auto.source) { $src = @('-s', $t.auto.source) }
            for ($try = 1; $try -le 3; $try++) {
                $wo = (winget install --id $t.auto.id -e @src --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
                Write-Host $wo
                if ($wo -notmatch '1618') { break }
                # 1618 = another Windows installer is still running (often a Windows update): wait and try again
                $w = if ($Lang -eq 'id') { '     Penginstal Windows lain masih berjalan. Menunggu 60 detik lalu mencoba lagi ({0}/3) ...' } else { '     Another Windows installer is still running. Waiting 60 seconds, then trying again ({0}/3) ...' }
                Say ($w -f $try) 'Yellow'; Start-Sleep -Seconds 60
            }
        }
        'manual' { Show-Manual $k; [void](Ask $T.afterMan 'c'); return }
        'npm' { Refresh-Path; if (Has 'npm') { npm install -g $t.auto.id | Out-Host } else { Say '     npm: install Node.js first' 'Yellow' } }
        'script' {
            $dir = Join-Path ([IO.Path]::GetTempPath()) ("bones_install_" + $k)
            if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
            New-Item -ItemType Directory -Force -Path $dir | Out-Null
            $f = Join-Path $dir 'install.ps1'
            try { Invoke-RestMethod -Uri $t.auto.id -OutFile $f; powershell -NoProfile -ExecutionPolicy Bypass -File $f | Out-Host } catch { Say ("     " + $_.Exception.Message) 'Yellow' }
        }
    }
    Refresh-Path
    if ($t.path_add) {
        Add-UserPath $t.path_add
        $m = if ($Lang -eq 'id') { '     (Pesan "not in your active PATH" di atas normal: MULAI sudah menambahkannya ke PATH.)' } else { '     (A "not in your active PATH" message above is fine: START already added it to PATH.)' }
        Say $m 'DarkGray'
    }
}

function Show-Manual([string]$k) {
    $t = Tool $k
    Say ''; Say ("  {0}: {1}" -f $T.man, $t.label) 'Cyan'
    Say ("  1. {0} {1}" -f $T.openurl, $t.url)
    $n = 2; foreach ($s in @($t.manual.$Lang)) { Say ("  {0}. {1}" -f $n, [Environment]::ExpandEnvironmentVariables($s)); $n++ }
    Say ("  {0}. {1}" -f $n, $T.yes)
    Say ("  -> {0}: [x] {1}" -f $T.ok, $t.label) 'Green'
    if (-not $DryRun) { try { Start-Process $t.url } catch { } }
}

# One missing item. AUTOMATIC <-> MANUAL can be switched at every prompt; the last choice sticks for the next items.
function Resolve-Item([string]$k) {
    $tries = 0
    while ($tries -lt 8) {
        $tries++
        if ($script:Mode -eq 'auto') {
            Install-Auto $k
            if ($DryRun -or (Test-Tool $k)) { return }
            Say ("  [ ] {0} {1}" -f (Tool $k).label, $T.miss) 'Yellow'
            $a = Ask $T.afterAuto 'm'
        } else {
            Show-Manual $k
            $a = Ask $T.afterMan 'c'
            if ($a -match '^[cC]$') { Refresh-Path; if ((Tool $k).path_add) { Add-UserPath (Tool $k).path_add }; if ($DryRun -or (Test-Tool $k)) { return }; Say ("  [ ] {0} {1}" -f (Tool $k).label, $T.miss) 'Yellow'; continue }
        }
        if ($a -match '^[oOaA]') { $script:Mode = 'auto' } elseif ($a -match '^[mM]') { $script:Mode = 'manual' } elseif ($a -match '^[sS]') { return }
    }
}

function Invoke-Checklist([string[]]$req, [string[]]$opt) {
    # deprecated tools: offer removal (they no longer work)
    foreach ($p in $V.deprecated.PSObject.Properties) {
        $d = $p.Value
        if ((Has $d.exe) -and -not $DryRun) {
            Say ''; Say ("{0}: {1}" -f $d.label, $d.why.$Lang) 'Yellow'
            if ((Ask ("{0} {1}" -f $d.label, $T.oldq) 'y') -match '^[yY]') { $r = @($d.remove); & $r[0] $r[1..($r.Count - 1)] | Out-Host; Refresh-Path }
        }
    }
    $missing = Show-Checklist $req $opt
    $script:Mode = $null; $round = 0
    while ($missing.Count -gt 0) {
        $round++; if ($round -gt 6) { Say $T.gate 'Red'; return $false }
        if ($null -eq $script:Mode) {
            $h = Ask $T.howq '1'
            if ($h -match '^(2|[mM])') { $script:Mode = 'manual' } elseif ($h -match '^(1|[oOaA])') { $script:Mode = 'auto' } else { Say $T.gate 'Red'; return $false }
            Say $T.switch 'DarkGray'
        }
        if ($script:Mode -eq 'auto') { Say $T.yes 'DarkGray' }
        foreach ($k in $missing) { Resolve-Item $k }
        if ($DryRun) { $script:SimInstalled = $true }   # simulation: pretend the installs worked so the gate can be seen opening
        $missing = Show-Checklist $req $opt
        if ($missing.Count -gt 0) {
            Say $T.still 'Yellow'
            $h = Ask $T.again '2'
            if ($h -match '^(1|[oOaA])') { $script:Mode = 'auto' } elseif ($h -match '^(2|[mM])') { $script:Mode = 'manual' } else { Say $T.gate 'Red'; return $false }
        }
    }
    Say $T.allok 'Green'
    foreach ($k in $opt) { if (-not (Test-Tool $k)) { if ((Ask ("{0} {1} (y/n)" -f $T.optq, (Tool $k).label) 'n') -match '^[yY]') { Install-Auto $k } } }
    foreach ($p in $V.tools.PSObject.Properties) { if ($p.Value.path_add) { Add-UserPath $p.Value.path_add } }
    $g = Find-Godot
    if ($g -and -not $DryRun) { [Environment]::SetEnvironmentVariable('GODOT', $g, 'User'); $env:GODOT = $g }
    return $true
}

# ---------------- tier, subscription, team ----------------
function Select-Team([string]$engine) {
    Step $T.s1
    Say $T.tiernote 'DarkGray'
    Say $T.tierq
    $tier = 'normal'; if ((Ask $T.pick '1') -eq '2') { $tier = 'magnum' }
    if (-not $engine) {
        Say $T.engq
        $engine = 'godot'; if ((Ask $T.pick '1') -eq '2') { $engine = 'roblox'; Say $T.robloxnote 'DarkGray' }
    }
    $team = @{ tier = $tier; engine = $engine }
    if ($tier -eq 'magnum') {
        $team.sub = 'claude+chatgpt'; $team.models = @('claude', 'codex', 'agy'); $team.config = 'team'
        if ((Ask $T.magq '1') -eq '2') { $team.main = 'codex'; $team.app = 'chatgpt_app'; $team.reviewer = 'claude' }
        else { $team.main = 'claude'; $team.app = 'claude_app'; $team.reviewer = 'codex' }
    } else {
        Say $T.subq
        $s = Ask $T.pick '1'
        $sub = switch ($s) { '2' { 'chatgpt' } '3' { 'google' } default { 'claude' } }
        if ($s -eq '4') { Say $T.nosub 'Yellow'; if (-not $DryRun) { try { Start-Process $V.subscriptions.claude.url } catch { } } }
        $S = $V.subscriptions.$sub
        $team.sub = $sub; $team.main = $S.main; $team.app = $S.app; $team.reviewer = $S.reviewer; $team.models = @($S.main, $S.reviewer); $team.config = 'duo'
    }
    Say ''; Say ("{0}: {1} = {2}; {3} = {4}" -f $T.team, $T.main, (Tool $team.main).label, $T.rev, (Tool $team.reviewer).label) 'Green'
    if ($tier -eq 'magnum') { Say ("  + {0}" -f (Tool 'agy').label) 'Green' }
    Say ("  {0}" -f (Tool $team.app).label) 'Green'
    Say ("  Engine: {0}" -f $V.engines.$engine.label) 'Green'
    return $team
}
function Get-EngineTools([string]$engine) {
    if (-not $engine) { $engine = 'godot' }
    return @($V.engines.$engine.tools)
}

# ---------------- sign-in ----------------
function Test-AiLogin([string]$k) {
    $t = Tool $k; $exe = Find-Exe $k
    if (-not $exe) { return $false }
    $st = @($t.status | Where-Object { $_ })
    if ($st.Count -eq 0) { return $null }
    return ((Invoke-Quiet $exe $st) -eq 0)
}
function Invoke-Smoke([string]$k) {
    $t = Tool $k; $exe = Find-Exe $k
    if (-not $exe) { return $false }
    $a = @($t.headless | Where-Object { $_ }) + @('Reply with exactly one word: OK')
    $job = Start-Job -ScriptBlock { param($e, $x) & $e @x 2>&1 | Out-String } -ArgumentList $exe, $a
    if (-not (Wait-Job $job -Timeout 180)) { Stop-Job $job; Remove-Job $job -Force; return $false }
    $out = [string](Receive-Job $job); Remove-Job $job -Force
    return ($out -match '\bOK\b')
}
function Connect-Ai([string]$k, [bool]$isMain) {
    $t = Tool $k
    if ($DryRun) { Say ("  [x] {0} (simulasi/simulation)" -f $t.label) 'Green'; return $true }
    for ($i = 0; $i -lt 3; $i++) {
        $st = Test-AiLogin $k
        if ($st -ne $true) {
            Say ''; Say ($T.ailogin -f $t.label, $t.account.$Lang) 'Cyan'
            $exe = Find-Exe $k
            $lg = @($t.login | Where-Object { $_ })
            if ($lg.Count -gt 0) { & $exe @lg } else { Say $T.cplogin 'Cyan'; & $exe }
        }
        Say ("  " + ($T.smoke -f $t.label)) 'DarkGray'
        if (Invoke-Smoke $k) { Say ("  [x] " + ($T.smokeok -f $t.label)) 'Green'; return $true }
        Say ("  [ ] " + ($T.smokebad -f $t.label)) 'Yellow'
        if ((Ask $T.retry '') -match '^[sS]') { break }
    }
    if ($isMain) { Say $T.skipmain 'Yellow' } else { Say $T.skiprev 'Yellow' }
    return $false
}
function Open-App([string]$k, [string]$dir) {
    $t = Tool $k
    if ($k -eq 'claude_app' -and (Has 'claude')) { Push-Location $dir; try { claude --desktop *> $null } catch { } finally { Pop-Location }; if ($LASTEXITCODE -eq 0) { return $true } }
    $exe = Find-Exe $k
    if ($exe) { try { Start-Process $exe; return $true } catch { } }
    return $false
}
function Connect-App([string]$k) {
    $t = Tool $k
    if ($DryRun) { Say ("  [x] {0} (simulasi/simulation)" -f $t.label) 'Green'; return }
    $exe = Find-Exe $k
    if ($exe) { try { Start-Process $exe } catch { } }
    $msg = if ($Lang -eq 'id') { "Aplikasi {0} terbuka. Login di sana dengan akun yang sama, lalu kembali ke jendela ini dan tekan Enter." } else { "{0} is open. Sign in there with the same account, then come back here and press Enter." }
    [void](Ask ($msg -f $t.label) '')
}
function Connect-GitHub {
    if ($DryRun) { return 'sim-user' }
    if ((Invoke-Quiet 'gh' @('auth', 'status')) -ne 0) {
        Say ''; Say ('*' * 70) 'Yellow'; Say $T.ghlogin 'Yellow'; Say ('*' * 70) 'Yellow'
        gh auth login --hostname github.com --git-protocol https --web --clipboard
    }
    $login = (gh api user --jq .login 2>$null | Out-String).Trim()
    return $login
}
function Set-GitIdentity([string]$repoDir) {
    if ($DryRun) { return }
    $login = (gh api user --jq .login 2>$null | Out-String).Trim(); $id = (gh api user --jq .id 2>$null | Out-String).Trim()
    if (-not $login -or -not $id) { return }
    $mail = "$id+$login@users.noreply.github.com"
    if (-not (git config --global user.name)) { git config --global user.name $login }
    if (-not (git config --global user.email)) { git config --global user.email $mail }
    if ($repoDir) { git -C $repoDir config user.name $login; git -C $repoDir config user.email $mail }
    Say $T.gitid 'DarkGray'
}

# ---------------- interview (resumable, saved after every answer) ----------------
function Get-Genres {
    $out = @()
    foreach ($f in Get-ChildItem (Join-Path $Root 'bones\genres') -Filter '*.md' | Where-Object { $_.Name -ne 'README.md' } | Sort-Object Name) {
        $first = ((Read-Utf8File $f.FullName) -split "`n")[0] -replace '^#\s*(Module:\s*)?', ''
        $out += , @($f.BaseName, $first.Trim())
    }
    return $out
}
function Get-Slug([string]$t) { $s = ($t.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'); if ($s.Length -gt 30) { $s = $s.Substring(0, 30).Trim('-') }; return $s }
$StateDir = $LogDir; if ($DryRun -and $OutDir) { $StateDir = $OutDir }
function Save-State($st) { Write-Utf8File (Join-Path $StateDir 'interview.json') (($st | ConvertTo-Json -Depth 6) + "`n") }
function Invoke-Interview([string]$ghLogin) {
    Step $T.s4
    $file = Join-Path $StateDir 'interview.json'
    $st = @{ answers = @{}; next = 0 }
    if (Test-Path $file) {
        $old = (Read-Utf8File $file) | ConvertFrom-Json
        if ($old.next -gt 0 -and -not $old.done) {
            if ((Ask ($T.resume -f ($old.next + 1)) 'y') -match '^[yY]') {
                $st.next = [int]$old.next
                foreach ($p in $old.answers.PSObject.Properties) { $st.answers[$p.Name] = [string]$p.Value }
            }
        }
    }
    $genres = Get-Genres
    $qs = @('name', 'pitch', 'dim', 'genre', 'loop', 'fun', 'back', 'plat', 'hours', 'weeks', 'exp', 'assets', 'mode', 'forbid', 'priv', 'repo')
    if ($script:Engine -eq 'roblox') { $qs = @($qs | Where-Object { $_ -notin @('dim', 'plat') }); $st.answers['dim'] = '3d'; $st.answers['plat'] = 'roblox' }
    for ($i = $st.next; $i -lt $qs.Count; $i++) {
        $q = $qs[$i]; $a = $st.answers
        switch ($q) {
            'name' { $v = Ask $T.q_name $ghLogin }
            'pitch' { $v = Ask $T.q_pitch '?' }
            'dim' { $v = '2d'; if ((Ask $T.q_dim '1') -eq '2') { $v = '3d' } }
            'genre' {
                $def = 1; for ($g = 0; $g -lt $genres.Count; $g++) { if (($a.dim -eq '3d' -and $genres[$g][0] -eq 'action-3d') -or ($a.dim -eq '2d' -and $genres[$g][0] -eq 'platformer-2d')) { $def = $g + 1 } }
                for ($g = 0; $g -lt $genres.Count; $g++) { Say ("   {0} = {1}" -f ($g + 1), $genres[$g][1]) }
                $nums = @((Ask $T.q_genre ([string]$def)) -split '[,\s]+' | Where-Object { $_ -match '^\d+$' -and [int]$_ -ge 1 -and [int]$_ -le $genres.Count } | Select-Object -First 2)
                if ($nums.Count -eq 0) { $nums = @([string]$def) }
                $v = (@($nums | ForEach-Object { $genres[[int]$_ - 1][0] }) -join ',')
            }
            'loop' { Say ''; Say $T.loopfirst 'DarkGray'; $v = Ask $T.q_loop '' }
            'fun' { $v = Ask $T.q_fun '' }
            'back' { $v = Ask $T.q_back '' }
            'plat' { $v = switch (Ask $T.q_plat '2') { '1' { 'windows' } '3' { 'windows,linux,web' } default { 'windows,web' } } }
            'hours' { $v = Ask $T.q_hours '8'; if ($v -notmatch '^\d{1,3}$') { $v = '8' } }
            'weeks' { $v = Ask $T.q_weeks '4'; if ($v -notmatch '^\d{1,2}$') { $v = '4' } }
            'exp' { $v = switch (Ask $T.q_exp '1') { '2' { 'some' } '3' { 'a-lot' } default { 'none' } } }
            'assets' { $v = switch (Ask $T.q_assets '1') { '2' { 'own' } '3' { 'ai' } default { 'cc0,ai,own' } } }
            'mode' { $v = 'auto'; if ((Ask $T.q_mode '1') -match '^(2|[mM])') { $v = 'manual' } }
            'forbid' { $v = Ask $T.q_forbid '' }
            'priv' { $v = 'private'; if ((Ask $T.q_priv 'y') -match '^[nN]') { $v = 'public' } }
            'repo' {
                $def = 'my-game'; if ($a.pitch -and $a.pitch -ne '?') { $w = (Get-Slug (($a.pitch -split '\s+' | Select-Object -First 4) -join ' ')); if ($w) { $def = $w } }
                while ($true) {
                    $v = Get-Slug (Ask $T.q_repo $def); if (-not $v) { $v = $def }
                    $taken = Test-Path (Join-Path (Join-Path $env:USERPROFILE 'Games') $v)
                    if (-not $taken -and -not $DryRun) { $taken = ((Invoke-Quiet 'gh' @('repo', 'view', $v)) -eq 0) }
                    if (-not $taken) { break }
                    Say $T.taken 'Yellow'; $def = "$v-2"
                    if ($null -ne $script:AnsQ -and $script:AnsQ.Count -eq 0) { $v = $def; break }
                }
            }
        }
        $st.answers[$q] = [string]$v; $st.next = $i + 1; Save-State $st
    }
    $st.done = $true; Save-State $st
    Say ''; Say ($T.expect -f $st.answers.hours, $st.answers.weeks) 'Green'
    return $st.answers
}

# ---------------- profile ----------------
function Q([string]$s) { return '"' + ($s -replace '"', "'") + '"' }
function New-ProfileText($a, $team, [string]$lang, $keep) {
    $mods = @($a.genre -split ',' | Where-Object { $_ })
    $plats = @($a.plat -split ',' | Where-Object { $_ })
    $assets = @($a.assets -split ',' | Where-Object { $_ })
    $first = (Get-Date).AddDays(7 * [int]$a.weeks).ToString('yyyy-MM-dd')
    $stage = 0; if ($keep -and $keep.stage) { $stage = $keep.stage }
    $ui = 'app'; if ($keep -and $keep.ui) { $ui = [string]$keep.ui }
    $pitch = ''; if ($a.pitch -and $a.pitch -ne '?') { $pitch = $a.pitch }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('# bones/profile.yaml - written by MULAI/START (bones/setup/setup.ps1). Public-safe: private words live in bones/profile.local.yaml.')
    [void]$sb.AppendLine('# Change tier/subscription: MULAI.cmd -> 2, or tell the AI "change tier" (bones.ps1 tier). Work mode: bones.ps1 mode auto|manual.')
    [void]$sb.AppendLine('owner:'); [void]$sb.AppendLine('  display_name: ' + (Q $a.name)); [void]$sb.AppendLine("  language: $lang"); [void]$sb.AppendLine("  experience: $($a.exp)")
    [void]$sb.AppendLine('game:'); [void]$sb.AppendLine('  pitch: ' + (Q $pitch)); [void]$sb.AppendLine("  genre: $($mods[0])"); [void]$sb.AppendLine("  dimension: $($a.dim)")
    $eng = 'godot'; if ($team.engine) { $eng = [string]$team.engine }
    [void]$sb.AppendLine('  genre_modules: [' + ($mods -join ', ') + ']'); [void]$sb.AppendLine("  engine: $eng"); [void]$sb.AppendLine('  platforms: [' + ($plats -join ', ') + ']')
    [void]$sb.AppendLine('  loop:'); [void]$sb.AppendLine('    core: ' + (Q $a.loop)); [void]$sb.AppendLine('    fun: ' + (Q $a.fun)); [void]$sb.AppendLine('    return: ' + (Q $a.back))
    [void]$sb.AppendLine("tier: $($team.tier)"); [void]$sb.AppendLine("subscription: $($team.sub)")
    [void]$sb.AppendLine("stage: $stage"); [void]$sb.AppendLine('interview_done: true'); [void]$sb.AppendLine("work_mode: $($a.mode)"); [void]$sb.AppendLine("ui: $ui"); [void]$sb.AppendLine("kit_version: $KitVersion")
    [void]$sb.AppendLine('team:'); [void]$sb.AppendLine("  size: $(@($team.models).Count)"); [void]$sb.AppendLine("  config: $($team.config)")
    [void]$sb.AppendLine("  main: $($team.main)"); [void]$sb.AppendLine("  app: $($team.app)"); [void]$sb.AppendLine("  reviewer: $($team.reviewer)"); [void]$sb.AppendLine('  models:')
    foreach ($m in @($team.models)) {
        $t = Tool $m
        $roles = @('reviewer'); $plan = 'free'
        if ($m -eq $team.main) { $roles = @('advisor', 'executor'); $plan = $team.sub }
        if ($team.tier -eq 'magnum' -and $m -ne $team.main -and $m -ne 'agy') { $roles = @('executor', 'reviewer'); $plan = $m }
        if ($team.tier -eq 'magnum' -and $m -eq $team.main) { $plan = $m }
        [void]$sb.AppendLine("    ${m}:"); [void]$sb.AppendLine("      cli: $($t.exe)"); [void]$sb.AppendLine("      vendor: $($t.vendor)"); [void]$sb.AppendLine("      plan: $plan")
        [void]$sb.AppendLine('      roles: [' + ($roles -join ', ') + ']'); [void]$sb.AppendLine('      quota: ' + (Q $t.quota.en))
    }
    [void]$sb.AppendLine('schedule:'); [void]$sb.AppendLine("  hours_per_week: $($a.hours)"); [void]$sb.AppendLine("  first_playable: $first")
    [void]$sb.AppendLine('assets:'); [void]$sb.AppendLine('  sources: [' + ($assets -join ', ') + ']')
    [void]$sb.AppendLine('repo:'); [void]$sb.AppendLine("  name: $($a.repo)"); [void]$sb.AppendLine("  visibility: $($a.priv)")
    return $sb.ToString()
}
function New-LocalProfileText($a) {
    $w = @($a.forbid -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | ForEach-Object { Q $_ })
    return "# PRIVATE (git-ignored). The privacy scan (bones.ps1 check, CI) fails if any of these words appears in the repo.`nforbidden_words: [" + ($w -join ', ') + "]`n"
}

function Read-AnswersFromProfile($p) {
    return @{ name = [string]$p.owner.display_name; pitch = [string]$p.game.pitch; dim = [string]$p.game.dimension; genre = (@($p.game.genre_modules) -join ',')
        plat = (@($p.game.platforms) -join ','); hours = [string]$p.schedule.hours_per_week; weeks = '4'; exp = [string]$p.owner.experience
        assets = (@($p.assets.sources) -join ','); mode = [string]$p.work_mode; priv = [string]$p.repo.visibility; repo = [string]$p.repo.name; forbid = ''
        loop = [string]$p.game.loop.core; fun = [string]$p.game.loop.fun; back = [string]$p.game.loop.return }
}

function New-DesktopShortcut([string]$work, [string]$name) {
    try {
        $desk = [Environment]::GetFolderPath('Desktop')
        $label = if ($Lang -eq 'id') { "Lanjutkan gim - $name" } else { "Continue game - $name" }
        $cmd = if ($Lang -eq 'id') { 'LANJUT.cmd' } else { 'CONTINUE.cmd' }
        $ws = New-Object -ComObject WScript.Shell
        $lnk = $ws.CreateShortcut((Join-Path $desk "$label.lnk"))
        $lnk.TargetPath = Join-Path $work $cmd; $lnk.WorkingDirectory = $work; $lnk.Save()
        Say ("{0}: {1}" -f $T.shortcut, $label) 'Green'
        return $label
    } catch { return $cmd }
}
function Start-Guide([string]$work, [bool]$first) {
    if ($DryRun) { Say 'SIMULATION: AI guide not started' 'Magenta'; return }
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-NoExit', '-File', (Join-Path $work 'scripts\bones.ps1'), 'go'); if ($first) { $a += '-First' }
    $sh = 'powershell'; if (Has 'pwsh') { $sh = 'pwsh' }   # PowerShell 7 when it is installed (doctor recommends it)
    Start-Process $sh -ArgumentList (@($a | ForEach-Object { Format-Arg $_ }) -join ' ') -WorkingDirectory $work
    Say $T.started 'Green'
}
function Test-IsKitRepo([string]$dir) {
    if (-not (Test-Path (Join-Path $dir '.git'))) { return $true }
    $o = (git -C $dir remote get-url origin 2>$null | Out-String).Trim()
    return ($o -match [regex]::Escape($V.kit_repo))
}

# ======================= main =======================
if (@('id', 'en') -notcontains $Lang) { $Lang = 'id'; if ((Ask 'Bahasa / Language? 1 = Bahasa Indonesia  2 = English' '1') -eq '2') { $Lang = 'en' } }
$T = $TX[$Lang]
Say ''; Say $T.title 'Green'
if ($DryRun) { Say ("{0} {1}" -f $T.sim, ($SimMissing -join ', ')) 'Magenta' }
$ProfilePath = Join-Path $Root 'bones\profile.yaml'
$existing = $null; if (Test-Path $ProfilePath) { $existing = Get-BonesYaml 'bones/profile.yaml' }
$isProject = (-not (Test-IsKitRepo $Root)) -and $existing -and ($existing.interview_done -ne $false)   # kit 0.1.0 profiles have no interview_done line

# ---- existing project: menu (or -Change from bones.ps1 tier) ----
if ($Change -and -not $existing) { Say 'No bones/profile.yaml here: run MULAI.cmd in your game project folder.' 'Red'; Pause-End; Stop-Setup 1 }
if (($isProject -and -not $DryRun) -or $Change) {   # a simulation of a NEW project also runs inside a game repo (CI)
    $choice = '2'; if (-not $Change) { $choice = Ask $T.menu '1' }
    switch ($choice) {
        '1' { Start-Guide $Root $false; Stop-Setup 0 }
        '4' { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Root 'scripts\bones.ps1') update; Pause-End; Stop-Setup 0 }
        '5' { Stop-Setup 0 }
        '3' {
            $team = @{ models = @($existing.team.models.Keys); main = [string]$existing.team.main; reviewer = [string]$existing.team.reviewer; app = [string]$existing.team.app }
            $models = @($team.models | Where-Object { $V.tools.$_ })
            if ($team.app -and $V.tools.($team.app)) { $models = @($team.app) + $models }
            Step $T.s2
            if (-not (Invoke-Checklist (@($V.base) + (Get-EngineTools ([string]$existing.game.engine)) + $models) @($V.optional))) { Pause-End; Stop-Setup 1 }
            Step $T.s3
            foreach ($m in @($models | Where-Object { -not (Tool $_).app })) { [void](Connect-Ai $m ($m -eq $team.main)) }
            Pause-End; Stop-Setup 0
        }
        default {
            $eng = [string]$existing.game.engine; if (-not $eng) { $eng = 'godot' }
            $team = Select-Team $eng
            Step $T.s2
            if (-not (Invoke-Checklist (@($V.base) + (Get-EngineTools $eng) + @($team.app) + @($team.models)) @($V.optional))) { Pause-End; Stop-Setup 1 }
            Step $T.s3
            foreach ($m in @($team.models)) { [void](Connect-Ai $m ($m -eq $team.main)) }
            Connect-App $team.app
            $a = Read-AnswersFromProfile $existing
            $text = New-ProfileText $a $team $Lang $existing
            $text = $text -replace '(?m)^  first_playable: .*$', ('  first_playable: ' + [string]$existing.schedule.first_playable)
            if ($DryRun) { $dst = $OutDir; if (-not $dst) { $dst = $LogDir }; Write-Utf8File (Join-Path $dst 'profile.yaml') $text; Say 'SIMULATION: profile written' 'Magenta'; Stop-Setup 0 }
            Write-Utf8File $ProfilePath $text
            & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Root 'scripts\bones.ps1') sync | Out-Host
            git -C $Root add -A bones/profile.yaml .mcp.json .codex .vscode .agents 2>$null
            git -C $Root commit -q -m "Switch tier/subscription to $($team.tier) / $($team.sub) (MULAI)" 2>$null
            git -C $Root push -q 2>$null
            Say $T.chdone 'Green'
            if ((Ask $T.startq 'y') -match '^[yY]') { Start-Guide $Root $false }
            Stop-Setup 0
        }
    }
}

# ---- new project ----
$stateFile = Join-Path $LogDir 'interview.json'
if ((Test-Path $stateFile) -and -not $DryRun) {
    $old = (Read-Utf8File $stateFile) | ConvertFrom-Json
    if ($old.work -and (Test-Path (Join-Path $old.work 'bones\profile.yaml'))) {
        if ((Ask ($T.found -f $old.work) 'y') -match '^[yY]') { Start-Guide $old.work $false; Stop-Setup 0 }
    }
}
# projects made earlier (for example with an older kit): continue one, update its kit, or start a new one
$gamesDir = Join-Path $env:USERPROFILE 'Games'
if (-not $DryRun -and (Test-Path $gamesDir)) {
    $projs = @(Get-ChildItem -Directory $gamesDir -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'bones\profile.yaml') })
    if ($projs.Count -gt 0) {
        Say ''; Say $T.projects 'Cyan'
        for ($i = 0; $i -lt $projs.Count; $i++) {
            $kv = ''; $kf = Join-Path $projs[$i].FullName 'bones\KIT_VERSION'; if (Test-Path $kf) { $kv = (Read-Utf8File $kf).Trim() }
            Say ("   {0} = {1}   (kit {2})" -f ($i + 1), $projs[$i].Name, $kv)
        }
        $pc = Ask $T.projq 'b'
        if ($pc -match '^\d+$' -and [int]$pc -ge 1 -and [int]$pc -le $projs.Count) { Start-Guide $projs[[int]$pc - 1].FullName $false; Stop-Setup 0 }
        if ($pc -match '^[uU]\s*(\d+)$' -and [int]$Matches[1] -ge 1 -and [int]$Matches[1] -le $projs.Count) {
            $pd = $projs[[int]$Matches[1] - 1].FullName
            & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $pd 'scripts\bones.ps1') update | Out-Host
            Pause-End; Stop-Setup 0
        }
    }
}
Say $T.steps 'DarkGray'
$team = Select-Team ''
$script:Engine = $team.engine
Step $T.s2
if (-not (Invoke-Checklist (@($V.base) + (Get-EngineTools $team.engine) + @($team.app) + @($team.models)) @($V.optional))) { Pause-End; Stop-Setup 1 }
Step $T.s3
$gh = Connect-GitHub
foreach ($m in @($team.models)) { [void](Connect-Ai $m ($m -eq $team.main)) }
Connect-App $team.app
$ans = Invoke-Interview $gh

Step $T.s5
$profileText = New-ProfileText $ans $team $Lang $null
$localText = New-LocalProfileText $ans
if ($DryRun) {
    $dst = $OutDir; if (-not $dst) { $dst = Join-Path $LogDir 'simulation' }
    Write-Utf8File (Join-Path $dst 'profile.yaml') $profileText
    Write-Utf8File (Join-Path $dst 'profile.local.yaml') $localText
    Say ("SIMULASI SELESAI / SIMULATION DONE -> {0}" -f $dst) 'Magenta'
    Stop-Setup 0
}

$work = $Root
if (Test-IsKitRepo $Root) {
    $games = Join-Path $env:USERPROFILE 'Games'
    New-Item -ItemType Directory -Force -Path $games | Out-Null
    $vis = '--private'; if ($ans.priv -eq 'public') { $vis = '--public' }
    Say $T.creating 'Cyan'
    Push-Location $games
    gh repo create $ans.repo --template $V.kit_repo $vis --clone | Out-Host
    Pop-Location
    $work = Join-Path $games $ans.repo
    for ($i = 0; $i -lt 10 -and (Test-Path (Join-Path $work '.git')) -and -not (Test-Path (Join-Path $work 'AGENTS.md')); $i++) { Start-Sleep -Seconds 3; git -C $work pull -q origin main 2>$null }
    if (-not (Test-Path (Join-Path $work 'AGENTS.md'))) { Say $T.repoFail 'Red'; Pause-End; Stop-Setup 1 }
}
Set-GitIdentity $work
Write-Utf8File (Join-Path $work 'bones\profile.yaml') $profileText
Write-Utf8File (Join-Path $work 'bones\profile.local.yaml') $localText
if ($team.engine -eq 'roblox') { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $work 'scripts\bones.ps1') engine roblox | Out-Host }
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $work 'scripts\bones.ps1') init | Out-Host
git -C $work add -A 2>$null
git -C $work commit -q -m "Set up the project with MULAI/START: profile, tier, AI team" 2>$null
git -C $work push -q 2>$null
$issueTitle = 'Find the core loop (loop canvas + gray-box variants)'
$have = (gh issue list -R "$gh/$($ans.repo)" --search $issueTitle --json number --jq 'length' 2>$null | Out-String).Trim()
if ($have -eq '0' -or -not $have) {
    $pitch = $ans.pitch; if ($pitch -eq '?') { $pitch = '(no idea yet - find one together with the owner first)' }
    $lp = @(); foreach ($kv in @(@('Core loop (every ~30 s)', $ans.loop), @('Why it is fun', $ans.fun), @('Why players come back', $ans.back))) { $x = $kv[1]; if (-not $x) { $x = '(not sure yet - find it with the owner)' }; $lp += "- $($kv[0]): $x" }
    $body = "Pillar: all`n`nLoop first: no systems (saving, progression, shop, economy, long story, UI polish) before the Loop gate in ``bones/STAGES.md``.`n`nGoal: with skill ``loop-lab``, write ``docs/LOOP.md`` (4-layer loop canvas) with the owner, starting from the pitch:`n> $pitch`n`n" + ($lp -join "`n") + "`n`nDone when:`n- [ ] the owner approved the loop canvas (30 seconds / session / meta / social)`n- [ ] 2-3 gray-box variants are listed, each with a success measure`n- [ ] one ``loop-experiment`` Issue exists per variant`n- [ ] ``docs/GAME_SOUL.md`` pillars match the loop"
    $bf = Join-Path $LogDir 'issue1.md'; Write-Utf8File $bf $body
    gh issue create -R "$gh/$($ans.repo)" --title $issueTitle --body-file $bf | Out-Host
}
Push-Location $work; try { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $work 'scripts\bones.ps1') labels | Out-Host } finally { Pop-Location }
$st = (Read-Utf8File $stateFile) | ConvertFrom-Json; $st | Add-Member -NotePropertyName work -NotePropertyValue $work -Force
Write-Utf8File $stateFile (($st | ConvertTo-Json -Depth 6) + "`n")
$label = New-DesktopShortcut $work $ans.repo

Step $T.done1
Say ("  {0}" -f $work) 'Green'
Say ("  https://github.com/{0}/{1}" -f $gh, $ans.repo) 'Green'
Say ($T.done2 -f $label) 'Green'
if ($work -ne $Root) { Say ''; Say ("{0} {1}" -f $T.zipnote, $work) 'DarkGray' }
Say ''
if ((Ask $T.startq 'y') -match '^[yY]') { Start-Guide $work $true }
Pause-End
Stop-Setup 0
