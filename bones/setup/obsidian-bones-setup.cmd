@echo off
rem obsidian-bones - SATU berkas untuk mulai / ONE file to start. Klik dua kali / double-click.
rem ID: mengunduh kit terbaru ke %USERPROFILE%\obsidian-bones, lalu menjalankan MULAI (pasang alat, login, wawancara, proyek gim).
rem EN: downloads the newest kit to %USERPROFILE%\obsidian-bones, then runs START (tools, sign-in, interview, your game project).
rem Safe to run again: an older kit there is replaced, your answers (logs) are kept, your game projects are never touched.
setlocal
set "BONES_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:BONES_SELF); $i=$s.IndexOf('#'+'PS-START'); iex $s.Substring($i)"
set "RC=%ERRORLEVEL%"
if not "%BONES_TEST%"=="1" if not "%RC%"=="0" pause
exit /b %RC%

#PS-START  (everything below is PowerShell, run by the line above; Windows PowerShell 5.1 or PowerShell 7; ASCII only)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
$Repo = 'MRaziqSY/obsidian-bones'
$IsId = ((Get-UICulture).Name -like 'id*') -or ((Get-Culture).Name -like 'id*')
if ($env:BONES_LANG) { $IsId = ($env:BONES_LANG -eq 'id') }
$Test = ($env:BONES_TEST -eq '1')
function M([string]$id, [string]$en) { if ($script:IsId) { return $id } else { return $en } }
function Say([string]$m, [string]$c = 'Gray') { Write-Host $m -ForegroundColor $c }

Say ''
Say '======================================================================' 'DarkCyan'
Say (M 'obsidian-bones - menyiapkan semuanya. Cukup tunggu, lalu jawab pertanyaannya.' 'obsidian-bones - getting everything ready. Just wait, then answer the questions.') 'Cyan'
Say '======================================================================' 'DarkCyan'

$KitHome = Join-Path $env:USERPROFILE 'obsidian-bones'
if ($env:BONES_HOME) { $KitHome = $env:BONES_HOME }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('obsidian-bones-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null
$Zip = Join-Path $Tmp 'kit.zip'

try {
    # 1. download the newest kit (latest release; the main branch if GitHub's API cannot be reached)
    if ($env:BONES_ZIP) {
        Copy-Item -LiteralPath $env:BONES_ZIP -Destination $Zip
        $Tag = 'local'
    } else {
        $Tag = $null
        try { $Tag = (Invoke-RestMethod -UseBasicParsing -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'obsidian-bones-setup' }).tag_name } catch { }
        $Url = "https://github.com/$Repo/archive/refs/heads/main.zip"
        if ($Tag) { $Url = "https://github.com/$Repo/archive/refs/tags/$Tag.zip" } else { $Tag = 'main' }
        Say ((M '1/3  Mengunduh kit {0} ...' '1/3  Downloading kit {0} ...') -f $Tag)
        $ok = $false
        for ($try = 1; $try -le 3 -and -not $ok; $try++) {
            try { Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $Zip -Headers @{ 'User-Agent' = 'obsidian-bones-setup' }; $ok = $true }
            catch { Say ((M '     Gagal ({0}/3): {1}. Mencoba lagi ...' '     Failed ({0}/3): {1}. Trying again ...') -f $try, $_.Exception.Message) 'Yellow'; Start-Sleep -Seconds (5 * $try) }
        }
        if (-not $ok) { throw (M 'Kit tidak bisa diunduh. Periksa internet, lalu klik dua kali berkas ini lagi.' 'The kit could not be downloaded. Check your internet, then double-click this file again.') }
    }

    # 2. extract next to the old kit, then swap (an old kit's logs = interview answers and the path of your project are kept)
    Say ((M '2/3  Mengekstrak ke {0} ...' '2/3  Extracting to {0} ...') -f $KitHome)
    $X = Join-Path $Tmp 'x'
    Expand-Archive -LiteralPath $Zip -DestinationPath $X -Force
    $Src = (Get-ChildItem -LiteralPath $X -Directory | Select-Object -First 1).FullName
    if (-not $Src -or -not (Test-Path -LiteralPath (Join-Path $Src 'bones\setup\setup.ps1'))) { throw (M 'Isi unduhan tidak dikenali (bones\setup\setup.ps1 tidak ada).' 'The download is not the kit (bones\setup\setup.ps1 is missing).') }
    $NewVer = (Get-Content -LiteralPath (Join-Path $Src 'bones\KIT_VERSION') -Raw).Trim()
    $OldVer = ''
    if (Test-Path -LiteralPath $KitHome) {
        $isKit = Test-Path -LiteralPath (Join-Path $KitHome 'bones\KIT_VERSION')
        $isGame = Test-Path -LiteralPath (Join-Path $KitHome 'bones\profile.yaml')
        if (-not $isKit -or $isGame) {
            # never overwrite something that is not an old kit (for example a game project with the same name)
            $KitHome = "$KitHome-kit"
            Say ((M '     Folder itu bukan kit lama; kit dipasang di {0}' '     That folder is not an old kit; the kit goes to {0}') -f $KitHome) 'Yellow'
        }
    }
    if (Test-Path -LiteralPath $KitHome) {
        $OldVer = (Get-Content -LiteralPath (Join-Path $KitHome 'bones\KIT_VERSION') -Raw).Trim()
        $OldLogs = Join-Path $KitHome 'logs'
        if (Test-Path -LiteralPath $OldLogs) { Copy-Item -LiteralPath $OldLogs -Destination (Join-Path $Src 'logs') -Recurse -Force }
        $Old = "$KitHome.old"
        if (Test-Path -LiteralPath $Old) { Remove-Item -LiteralPath $Old -Recurse -Force -ErrorAction SilentlyContinue }
        try { Rename-Item -LiteralPath $KitHome -NewName (Split-Path -Leaf $Old) }
        catch {
            # a file is still open (for example an old MULAI window): copy over the old folder instead
            Get-ChildItem -LiteralPath $Src -Force | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $KitHome -Recurse -Force }
            $Src = $null
        }
    }
    if ($Src) {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $KitHome) | Out-Null
        try { Move-Item -LiteralPath $Src -Destination $KitHome } catch { Copy-Item -LiteralPath $Src -Destination $KitHome -Recurse -Force }
    }
    Get-ChildItem -LiteralPath $KitHome -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue
    if ($OldVer) { Say ((M '     Kit diperbarui: {0} -> {1} (jawaban lama tetap tersimpan).' '     Kit updated: {0} -> {1} (your earlier answers are kept).') -f $OldVer, $NewVer) 'Green' }
    else { Say ((M '     Kit {0} siap.' '     Kit {0} ready.') -f $NewVer) 'Green' }
} catch {
    Say ''; Say ('  ' + $_.Exception.Message) 'Red'
    Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
    exit 1
}
Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue

# 3. run MULAI / START from the kit folder (same window)
Say (M '3/3  Menjalankan MULAI ...' '3/3  Starting START ...')
$Setup = Join-Path $KitHome 'bones\setup\setup.ps1'
$A = @('-NoProfile', '-ExecutionPolicy', 'Bypass')
if (-not $Test) { $A += '-NoExit' }
$A += @('-File', $Setup)
if ($env:BONES_LANG) { $A += @('-Lang', $env:BONES_LANG) }   # tests; a person is asked the language first (MULAI)
if ($env:BONES_SIMULATE) { $A += @('-Simulate', $env:BONES_SIMULATE) }
if ($env:BONES_ANSWERS) { $A += @('-Answers', $env:BONES_ANSWERS) }
if ($env:BONES_OUTDIR) { $A += @('-OutDir', $env:BONES_OUTDIR) }
Set-Location -LiteralPath $KitHome
& powershell @A
exit $LASTEXITCODE
