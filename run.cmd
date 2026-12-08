@echo off
rem Starts run.ps1 without the "running scripts is disabled" error.
rem The permission only applies to this one process, no system setting is changed.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run.ps1" %*
exit /b %ERRORLEVEL%
