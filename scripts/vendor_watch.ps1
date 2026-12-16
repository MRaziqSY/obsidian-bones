# Vendor watch (run monthly by .github/workflows/vendor-watch.yml in the kit repository only).
# Checks every URL in bones/vendors.json (download, docs, pricing, watch lists) and the age of the price check.
# Prints problems; exit 1 when something needs a human look, so the workflow opens an Issue.
$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot 'lib/common.ps1')
$V = (Read-Utf8File (Join-Path $script:Root 'bones/vendors.json')) | ConvertFrom-Json
$urls = @{}
foreach ($p in $V.tools.PSObject.Properties) {
    foreach ($u in @($p.Value.url) + @($p.Value.watch)) { if ($u -and $u -match '^https://') { $urls[$u] = $p.Name } }
    if ($p.Value.auto.type -eq 'script') { $urls[[string]$p.Value.auto.id] = $p.Name }
}
foreach ($p in $V.subscriptions.PSObject.Properties) { $urls[[string]$p.Value.url] = "subscription $($p.Name)" }
$problems = @()
foreach ($u in $urls.Keys | Sort-Object) {
    $code = 0
    try { $r = Invoke-WebRequest -Uri $u -Method Get -UseBasicParsing -MaximumRedirection 5 -TimeoutSec 30 -Headers @{ 'User-Agent' = 'obsidian-bones-vendor-watch' }; $code = [int]$r.StatusCode }
    catch { if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode } }
    if ($code -ge 200 -and $code -lt 400) { Write-Host "  [ OK ] $code $u ($($urls[$u]))" }
    elseif ($code -eq 403 -or $code -eq 429) { Write-Host "  [WARN] $code $u ($($urls[$u])) - the site blocks robots; check by hand" }
    else { $problems += "$code $u ($($urls[$u]))"; Write-Host "  [FAIL] $code $u ($($urls[$u]))" }
}
$age = ((Get-Date) - [datetime]::ParseExact([string]$V.checked, 'yyyy-MM-dd', $null)).Days
if ($age -gt 60) { $problems += "bones/vendors.json was checked $age days ago: re-check prices, sign-in and free quotas on the official pages" }
foreach ($p in $V.deprecated.PSObject.Properties) { Write-Host "  [INFO] deprecated: $($p.Value.label) -> $($p.Value.replaced_by)" }
if ($problems.Count -gt 0) {
    $body = "The monthly vendor watch found something to check (a vendor may have changed a download, a sign-in or a plan):`n`n" + (($problems | ForEach-Object { "- $_" }) -join "`n") + "`n`nUpdate bones/vendors.json (and tiers.md), run bones.ps1 check, release a patch."
    Write-Utf8File (Join-Path $script:Root 'logs/vendor-watch.md') $body
    exit 1
}
Write-Host 'VENDOR WATCH: all good'
