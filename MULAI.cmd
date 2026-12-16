@echo off
rem obsidian-bones: klik dua kali. Memasang alat, login, wawancara singkat, membuat repo gim Anda. Di proyek yang sudah jadi: lanjut, ganti tier, update kit.
cd /d "%~dp0"
if not exist logs mkdir logs
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0bones\setup\setup.ps1"
