# Shared helpers for bones.ps1 (PowerShell 7 target, Windows PowerShell 5.1 compatible).

$script:Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$script:OnWindows = ($PSVersionTable.PSVersion.Major -lt 6) -or $IsWindows

# UTF-8 console: AI CLIs print UTF-8 (dashes, emoji); without this Windows decodes them as an old code page (mojibake in logs)
try { [Console]::OutputEncoding = New-Object Text.UTF8Encoding($false) } catch { }

# Quote one argument for Start-Process / a command line (paths with spaces, e.g. C:\Users\First Last\Games\x)
function Format-Arg([string]$s) { if ($s -match '[\s"]' -or $s -eq '') { return '"' + ($s -replace '"', '\"') + '"' }; return $s }

# Run a native check quietly and return only its exit code. Plain `*> $null` still writes red NativeCommandError
# lines into the MULAI transcript on Windows PowerShell 5.1, which scares new users.
function Invoke-Quiet([string]$Exe, [string[]]$ArgList) {
    $o = [IO.Path]::GetTempFileName(); $e = [IO.Path]::GetTempFileName()
    try {
        $sp = @{ FilePath = $Exe; NoNewWindow = $true; Wait = $true; PassThru = $true; RedirectStandardOutput = $o; RedirectStandardError = $e }
        if (@($ArgList).Count -gt 0) { $sp.ArgumentList = (@($ArgList | ForEach-Object { Format-Arg $_ }) -join ' ') }
        $p = Start-Process @sp
        return $p.ExitCode
    } catch { return 1 } finally { Remove-Item $o, $e -Force -ErrorAction SilentlyContinue }
}

function Write-Ok([string]$m)   { Write-Host "  [ OK ] $m" -ForegroundColor Green }
function Write-Bad([string]$m)  { Write-Host "  [FAIL] $m" -ForegroundColor Red }
function Write-Warn2([string]$m){ Write-Host "  [WARN] $m" -ForegroundColor Yellow }
function Write-Info([string]$m) { Write-Host "  $m" }

function Write-Utf8File([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $Text = $Text -replace "`r`n", "`n"
    [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($false)))
}

# JSON with 2-space indentation, identical in Windows PowerShell 5.1 and PowerShell 7 (5.1's ConvertTo-Json indents oddly)
function ConvertTo-PrettyJson($Object, [int]$Depth = 10) {
    $c = $Object | ConvertTo-Json -Depth $Depth -Compress
    $sb = New-Object System.Text.StringBuilder; $ind = 0; $inStr = $false; $esc = $false
    for ($i = 0; $i -lt $c.Length; $i++) {
        $ch = $c[$i]
        if ($inStr) { [void]$sb.Append($ch); if ($esc) { $esc = $false } elseif ($ch -eq '\') { $esc = $true } elseif ($ch -eq '"') { $inStr = $false }; continue }
        switch ($ch) {
            '"' { $inStr = $true; [void]$sb.Append($ch) }
            { $_ -eq '{' -or $_ -eq '[' } {
                $close = if ($ch -eq '{') { '}' } else { ']' }
                if ($i + 1 -lt $c.Length -and $c[$i + 1] -eq $close) { [void]$sb.Append($ch).Append($close); $i++; break }
                $ind++; [void]$sb.Append($ch).Append("`n").Append('  ' * $ind)
            }
            { $_ -eq '}' -or $_ -eq ']' } { $ind--; [void]$sb.Append("`n").Append('  ' * $ind).Append($ch) }
            ',' { [void]$sb.Append(",`n").Append('  ' * $ind) }
            ':' { [void]$sb.Append(': ') }
            default { [void]$sb.Append($ch) }
        }
    }
    return $sb.ToString()
}

function Read-Utf8File([string]$Path) { [IO.File]::ReadAllText($Path, (New-Object Text.UTF8Encoding($false))) }

# --- Minimal YAML subset: nested maps by indentation, inline lists [a, b], scalars, # comments ---
function ConvertFrom-BonesScalar([string]$v) {
    $v = $v.Trim()
    if ($v.Length -ge 2 -and (($v[0] -eq '"' -and $v[-1] -eq '"') -or ($v[0] -eq "'" -and $v[-1] -eq "'"))) { return $v.Substring(1, $v.Length - 2) }
    if ($v -eq 'true') { return $true }
    if ($v -eq 'false') { return $false }
    return $v
}

function ConvertFrom-BonesYaml([string]$Text) {
    $root = [ordered]@{}
    $stack = New-Object System.Collections.ArrayList
    [void]$stack.Add(@{ Indent = -1; Map = $root })
    foreach ($raw in ($Text -split "`n")) {
        $line = $raw.TrimEnd("`r")
        if ($line -match '^\s*(#.*)?$') { continue }
        # strip inline comment that is not inside quotes
        if ($line -match '^(?<body>[^"#]*("[^"]*"[^"#]*)*)\s+#.*$') { $line = $Matches['body'] }
        if ($line -notmatch '^(?<ind>\s*)(?<key>[^:\s][^:]*):\s*(?<val>.*)$') { continue }
        $ind = $Matches['ind'].Length; $key = $Matches['key'].Trim(); $val = $Matches['val'].Trim()
        while ($stack[$stack.Count - 1].Indent -ge $ind) { $stack.RemoveAt($stack.Count - 1) }
        $parent = $stack[$stack.Count - 1].Map
        if ($val -eq '') {
            $child = [ordered]@{}; $parent[$key] = $child
            [void]$stack.Add(@{ Indent = $ind; Map = $child })
        } elseif ($val.StartsWith('[') -and $val.EndsWith(']')) {
            $inner = $val.Substring(1, $val.Length - 2).Trim()
            $items = @()
            if ($inner -ne '') { foreach ($p in ($inner -split ',')) { $items += ,(ConvertFrom-BonesScalar $p) } }
            $parent[$key] = $items
        } else {
            $parent[$key] = ConvertFrom-BonesScalar $val
        }
    }
    return $root
}

function Get-BonesYaml([string]$RelPath) {
    $p = Join-Path $script:Root $RelPath
    if (-not (Test-Path $p)) { return $null }
    return ConvertFrom-BonesYaml (Read-Utf8File $p)
}

function Get-Profile {
    $p = Get-BonesYaml 'bones/profile.yaml'
    if ($null -eq $p) { $p = Get-BonesYaml 'bones/profile.example.yaml' }
    return $p
}

function Get-LocalProfile { return Get-BonesYaml 'bones/profile.local.yaml' }

function Get-ToolVersion([string]$Exe, [string[]]$VersionArgs = @('--version')) {
    $cmd = Get-Command $Exe -ErrorAction SilentlyContinue
    if (-not $cmd) { return $null }
    try {
        $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $out = (& $Exe @VersionArgs 2>&1 | Out-String)
        $ErrorActionPreference = $prev
        if ($out -match 'was not found|is not recognized') { return $null }
        $lines = @($out -split "`n" | Where-Object { $_.Trim() -ne '' })
        if ($lines.Count -gt 0) { return ([string]$lines[0]).Trim() } else { return 'installed' }
    } catch { return 'installed' }
}

function Find-Godot {
    if ($env:GODOT -and (Test-Path $env:GODOT)) { return $env:GODOT }
    foreach ($n in @('godot', 'godot4', 'Godot_v4.8-stable_win64_console.exe')) {
        $c = Get-Command $n -ErrorAction SilentlyContinue
        if ($c) { return $c.Source }
    }
    $userGodot = [Environment]::GetEnvironmentVariable('GODOT', 'User')
    if ($userGodot -and (Test-Path $userGodot)) { return $userGodot }
    if ($script:OnWindows -and $env:LOCALAPPDATA) {
        # winget installs Godot as a portable zip without a `godot` command (unless admin), so search its package folder too
        foreach ($d in @('Programs\Godot', 'Microsoft\WinGet\Packages')) {
            $hit = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA $d) -Filter 'Godot_v4*_console.exe' -Recurse -ErrorAction SilentlyContinue |
                Sort-Object FullName -Descending | Select-Object -First 1
            if ($hit) { return $hit.FullName }
        }
    }
    return $null
}
