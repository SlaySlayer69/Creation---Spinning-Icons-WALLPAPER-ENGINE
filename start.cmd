@echo off
rem Starts the program detection and adds it to Windows startup. Undo with uninstall.cmd.
set "DETECT=%~dp0detect.ps1"
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'powershell.exe' -and $_.CommandLine -and $_.CommandLine.Contains($env:DETECT) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Startup')+'\WallpaperIcons.lnk'); $s.TargetPath='powershell.exe'; $s.Arguments='-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File '+[char]34+$env:DETECT+[char]34; $s.WindowStyle=7; $s.Save()"
if errorlevel 1 (echo Could not add the detection to Windows startup.) else (echo The detection now starts with Windows. Run uninstall.cmd to undo this.)
start "" powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%DETECT%"
echo Program detection started.
pause
