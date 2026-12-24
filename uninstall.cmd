@echo off
rem Stops the program detection and removes it from Windows startup.
set "DETECT=%~dp0detect.ps1"
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.CommandLine -and $_.CommandLine.Contains($env:DETECT) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
powershell -NoProfile -Command "Remove-Item -ErrorAction SilentlyContinue ([Environment]::GetFolderPath('Startup')+'\WallpaperIcons.lnk')"
echo Program detection stopped and removed from startup.
pause
