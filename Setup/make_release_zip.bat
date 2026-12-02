@echo off
setlocal

rem SPDX-License-Identifier: GPL-3.0-only
rem Package the AUF2, matching source, licenses, and sample images.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0make_release_zip.ps1" %*
exit /b %errorlevel%
