@echo off
rem Builds DoW4SelectFix.exe from source.
rem Needs AutoHotkey v2 (https://www.autohotkey.com) and Ahk2Exe
rem (https://github.com/AutoHotkey/Ahk2Exe/releases) unpacked next to this file:
rem   ahk\AutoHotkey64.exe
rem   a2e\Ahk2Exe.exe
"%~dp0a2e\Ahk2Exe.exe" /in "%~dp0DoW4SelectFix.ahk" /out "%~dp0DoW4SelectFix.exe" /base "%~dp0ahk\AutoHotkey64.exe"
