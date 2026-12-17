@echo off
rem obsidian-bones: klik dua kali untuk melanjutkan gim Anda. AI pemandu terbuka di folder ini dan memandu dari posisi terakhir.
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0scripts\bones.ps1" go %*
