@echo off
rem obsidian-bones: double-click to continue your game. Your AI guide opens in this folder and continues from where you stopped.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\bones.ps1" go %*
