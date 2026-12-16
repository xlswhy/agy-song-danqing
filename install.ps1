$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:USERPROFILE '.gemini\config\plugins\agy-song-danqing'

# Auto-detect native node.exe to avoid Windows non-ASCII username agy-node.cmd bug
$nodeCmd = (Get-Command node.exe -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $nodeCmd) {
  $cand = Join-Path $env:LOCALAPPDATA 'Programs\nodejs\node.exe'
  if (Test-Path $cand) { $nodeCmd = $cand } else { $nodeCmd = 'node' }
}

if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest

$sidecarJsonPath = Join-Path $dest 'sidecars\song_danqing\sidecar.json'
$sc = @{
  name = 'song_danqing'
  command = $nodeCmd
  args = @('server.mjs')
  restart = 'always'
} | ConvertTo-Json -Depth 5
[IO.File]::WriteAllText($sidecarJsonPath, $sc, [Text.UTF8Encoding]::new($false))

Write-Host "已安装 宋韵丹青 (agy-song-danqing) 到: $dest" -ForegroundColor Green
Write-Host "Sidecar Node 路径已锁定为: $nodeCmd" -ForegroundColor Cyan
Write-Host "请重启 Antigravity 生效。" -ForegroundColor Yellow