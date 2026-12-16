@echo off
cd /d "%~dp0"
copy /b JARVIS-MK_86_STARK.exe.part0+JARVIS-MK_86_STARK.exe.part1+JARVIS-MK_86_STARK.exe.part2+JARVIS-MK_86_STARK.exe.part3+JARVIS-MK_86_STARK.exe.part4 JARVIS-MK_86_STARK.exe
certutil -hashfile JARVIS-MK_86_STARK.exe SHA256
echo Expected: cd58a816d07c56e96b82ef31d4e66ed0cec9d180c828660cebf5f1ac33a1ce16
pause
