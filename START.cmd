@echo off
rem obsidian-bones: double-click me. Installs the tools you choose, logs in to GitHub and prepares your game repo.
cd /d "%~dp0"
if not exist logs mkdir logs
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0bones\setup\setup.ps1"
