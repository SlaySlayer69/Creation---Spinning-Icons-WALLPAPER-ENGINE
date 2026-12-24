# Detects running programs and tells the wallpaper (writes state.js). Reads process names only.
$ErrorActionPreference = 'SilentlyContinue'
$mutex = New-Object System.Threading.Mutex($false, 'WallpaperIconDetect')
if (-not $mutex.WaitOne(0)) { exit }
Add-Type -Name W -Namespace N -MemberDefinition @'
[DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(System.IntPtr h, out uint pid);
'@
Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class TaskbarWindows {
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
  [DllImport("user32.dll", EntryPoint="GetWindowLongW")] static extern int GetWindowLong(IntPtr h, int index);
  [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int attr, out int value, int size);
  // process ids of all windows that have a button in the taskbar
  public static int[] Pids() {
    var result = new List<int>();
    EnumWindows(delegate(IntPtr h, IntPtr l) {
      if (!IsWindowVisible(h) || GetWindowTextLength(h) == 0) return true;
      int ex = GetWindowLong(h, -20);
      bool appWindow = (ex & 0x40000) != 0;
      if (!appWindow && ((ex & 0x80) != 0 || (ex & 0x08000000) != 0 || GetWindow(h, 4) != IntPtr.Zero)) return true;
      int cloaked = 0;
      DwmGetWindowAttribute(h, 14, out cloaked, 4);
      if (cloaked == 1) return true;   // hidden by the app itself (2 = other virtual desktop, still counted)
      var cls = new StringBuilder(64);
      GetClassName(h, cls, 64);
      uint pid;
      GetWindowThreadProcessId(h, out pid);
      if (cls.ToString() == "ApplicationFrameWindow") {
        IntPtr core = FindWindowEx(h, IntPtr.Zero, "Windows.UI.Core.CoreWindow", null);
        if (core != IntPtr.Zero) GetWindowThreadProcessId(core, out pid);
      }
      result.Add((int)pid);
      return true;
    }, IntPtr.Zero);
    return result.ToArray();
  }
}
'@
Add-Type -AssemblyName System.Drawing
Add-Type -Name I -Namespace N -MemberDefinition @'
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern uint PrivateExtractIcons(string file, int index, int cx, int cy, System.IntPtr[] icons, uint[] ids, uint count, uint flags);
[DllImport("user32.dll")] public static extern bool DestroyIcon(System.IntPtr h);
'@
$skip = 'explorer','ApplicationFrameHost','TextInputHost','SystemSettings','ShellExperienceHost','wallpaper32','wallpaper64','ui32','wallpaperui','svchost','powershell','NVIDIA Overlay'
$myDir = Join-Path $PSScriptRoot 'myicons'
$exeIcons = @{}
$lastSig = $null
$version = 0

function Get-ExeIcon($path) {
  $h = New-Object IntPtr[] 1; $ids = New-Object uint32[] 1
  [void][N.I]::PrivateExtractIcons($path, 0, 256, 256, $h, $ids, 1, 0)
  if ($h[0] -eq [IntPtr]::Zero) { return $null }
  $bmp = [System.Drawing.Icon]::FromHandle($h[0]).ToBitmap()
  $ms = New-Object IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  [void][N.I]::DestroyIcon($h[0]); $bmp.Dispose()
  return 'data:image/png;base64,' + [Convert]::ToBase64String($ms.ToArray())
}
function Get-Id($name) { if ($map.ContainsKey($name)) { $map[$name] } else { 'x:' + $name } }

$recent = New-Object System.Collections.ArrayList
while ($true) {
  # programs.json is re-read each round, so edits apply without a restart
  $map = @{}
  $json = Get-Content -Raw (Join-Path $PSScriptRoot 'programs.json') | ConvertFrom-Json
  foreach ($p in $json.PSObject.Properties) { $map[$p.Name] = $p.Value }
  $tbPids = @([TaskbarWindows]::Pids())
  $procs = @(Get-Process | Where-Object { ($_.MainWindowHandle -ne 0 -or $tbPids -contains $_.Id) -and $skip -notcontains $_.ProcessName })
  $taskbar = @($procs | Where-Object { $tbPids -contains $_.Id } | ForEach-Object { Get-Id $_.ProcessName } | Select-Object -Unique)
  $running = @($procs | ForEach-Object { Get-Id $_.ProcessName } | Select-Object -Unique)
  # unknown programs: take the icon from the .exe itself
  foreach ($pr in $procs) {
    $key = Get-Id $pr.ProcessName
    if ($key.StartsWith('x:') -and -not $exeIcons.ContainsKey($key) -and $pr.Path) { $exeIcons[$key] = Get-ExeIcon $pr.Path }
  }
  $fg = [uint32]0
  [void][N.W]::GetWindowThreadProcessId([N.W]::GetForegroundWindow(), [ref]$fg)
  $name = (Get-Process -Id $fg).ProcessName
  if ($name -and $skip -notcontains $name) { $id = Get-Id $name; $recent.Remove($id); $recent.Insert(0, $id) }
  $ordered = @($recent | Where-Object { $running -contains $_ }) + @($running | Where-Object { $recent -notcontains $_ })
  # your own pictures win: myicons\<process name>.png (or .jpg/.svg), myicons\default.png
  $files = @(Get-ChildItem $myDir -File | Where-Object { '.png','.jpg','.jpeg','.svg','.webp' -contains $_.Extension.ToLower() })
  $sig = (($files | ForEach-Object { $_.Name + $_.LastWriteTimeUtc.Ticks }) -join '|') + '#' + (($exeIcons.Keys | Sort-Object) -join '|')
  if ($sig -ne $lastSig) {
    $lastSig = $sig
    $version = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $icons = @{}
    foreach ($k in $exeIcons.Keys) { if ($exeIcons[$k]) { $icons[$k] = $exeIcons[$k] } }
    foreach ($f in $files) {
      $ext = $f.Extension.ToLower().TrimStart('.')
      $mime = @{ png='image/png'; jpg='image/jpeg'; jpeg='image/jpeg'; svg='image/svg+xml'; webp='image/webp' }[$ext]
      $key = if ($f.BaseName -eq 'default') { 'default' } else { Get-Id $f.BaseName }
      $icons[$key] = 'data:' + $mime + ';base64,' + [Convert]::ToBase64String([IO.File]::ReadAllBytes($f.FullName))
    }
    [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'icons.js'), 'window.__icons&&window.__icons(' + (ConvertTo-Json $icons -Compress) + ');')
  }
  $apps = ($ordered | ForEach-Object { '"' + $_ + '"' }) -join ','
  $tb = ($taskbar | ForEach-Object { '"' + $_ + '"' }) -join ','
  $last = if ($ordered.Count) { $ordered[0] } else { '' }
  $t = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
  [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'state.js'), "window.__state&&window.__state({`"apps`":[$apps],`"taskbar`":[$tb],`"last`":`"$last`",`"t`":$t,`"icons`":$version});")
  Start-Sleep -Seconds 2
}
