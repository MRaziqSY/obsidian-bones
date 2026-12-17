# Checks the profile written by a setup simulation. Usage: verify_setup_sim.ps1 <outdir> <case: id-normal | en-magnum | id-roblox>
param([string]$Out, [string]$Case)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\lib\common.ps1')
$p = ConvertFrom-BonesYaml (Read-Utf8File (Join-Path $Out 'profile.yaml'))
$l = ConvertFrom-BonesYaml (Read-Utf8File (Join-Path $Out 'profile.local.yaml'))
$fail = @()
function Want($name, $got, $exp) { if ([string]$got -ne [string]$exp) { $script:fail += "$name = '$got' (expected '$exp')" } }
Want 'interview_done' $p.interview_done $true
Want 'stage' $p.stage '0'
Want 'ui' $p.ui 'app'
Want 'kit_version' $p.kit_version ((Read-Utf8File (Join-Path $PSScriptRoot '..\..\bones\KIT_VERSION')).Trim())
if ($Case -eq 'id-normal') {
    Want 'owner.language' $p.owner.language 'id'; Want 'tier' $p.tier 'normal'; Want 'subscription' $p.subscription 'claude'
    Want 'team.main' $p.team.main 'claude'; Want 'team.app' $p.team.app 'claude_app'; Want 'team.reviewer' $p.team.reviewer 'agy'
    Want 'models' (@($p.team.models.Keys) -join ',') 'claude,agy'; Want 'dimension' $p.game.dimension '3d'
    Want 'genre_modules' (@($p.game.genre_modules) -join ',') 'action-3d'; Want 'platforms' (@($p.game.platforms) -join ',') 'windows,web'
    Want 'hours' $p.schedule.hours_per_week '6'; Want 'repo.visibility' $p.repo.visibility 'private'; Want 'repo.name' $p.repo.name 'kamu-adalah-robot-kecil'
    Want 'forbidden_words' (@($l.forbidden_words).Count) 2
    Want 'pitch' $p.game.pitch 'Kamu adalah robot kecil yang harus mengumpulkan baterai sebelum gelap.'
    Want 'engine' $p.game.engine 'godot'; Want 'loop.core' $p.game.loop.core 'Mengambil baterai lalu kabur dari bayangan'
    Want 'loop.return' $p.game.loop.return 'Ada baterai emas baru tiap hari'
} elseif ($Case -eq 'id-roblox') {
    Want 'owner.language' $p.owner.language 'id'; Want 'tier' $p.tier 'normal'; Want 'team.main' $p.team.main 'claude'
    Want 'engine' $p.game.engine 'roblox'; Want 'dimension' $p.game.dimension '3d'; Want 'platforms' (@($p.game.platforms) -join ',') 'roblox'
    Want 'genre_modules' (@($p.game.genre_modules) -join ',') 'action-3d'; Want 'repo.name' $p.repo.name 'nelayan-badai'
    Want 'loop.core' $p.game.loop.core 'Menangkap ikan dengan menekan tepat waktu lalu menjualnya di dermaga'
    Want 'loop.fun' $p.game.loop.fun 'Bunyi dan kilau saat ikan langka tertangkap'
    Want 'loop.return' $p.game.loop.return 'Ikan langka baru setiap hari dan papan skor teman'
    Want 'forbidden_words' (@($l.forbidden_words).Count) 0
} else {
    Want 'owner.language' $p.owner.language 'en'; Want 'tier' $p.tier 'magnum'; Want 'team.main' $p.team.main 'codex'
    Want 'team.app' $p.team.app 'chatgpt_app'; Want 'team.reviewer' $p.team.reviewer 'claude'; Want 'config' $p.team.config 'team'
    Want 'models' (@($p.team.models.Keys) -join ',') 'claude,codex,agy'; Want 'dimension' $p.game.dimension '2d'
    Want 'genre_modules' (@($p.game.genre_modules) -join ',') 'platformer-2d'; Want 'repo.visibility' $p.repo.visibility 'public'; Want 'repo.name' $p.repo.name 'heavy-test'
    Want 'claude roles' (@($p.team.models.claude.roles) -join ',') 'executor,reviewer'; Want 'codex roles' (@($p.team.models.codex.roles) -join ',') 'advisor,executor'
    Want 'forbidden_words' (@($l.forbidden_words).Count) 0
    Want 'engine' $p.game.engine 'godot'; Want 'loop.core (empty)' $p.game.loop.core ''
}
if ($fail.Count -gt 0) { $fail | ForEach-Object { Write-Host "  [FAIL] $_" -ForegroundColor Red }; exit 1 }
Write-Host "  [ OK ] setup simulation '$Case': profile and private profile are correct" -ForegroundColor Green
