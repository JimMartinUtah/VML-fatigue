# Runs this copy of the Virtual Muscle Lab on this computer only.
# It listens on "localhost", so no other computer can reach it.
# Close this window to stop the lab.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. Copy the current app.py into app.json (the file the browser actually loads),
#    so any edits you make to app.py show up the next time you start the lab.
$src  = [IO.File]::ReadAllText((Join-Path $root 'app.py'))
$json = ConvertTo-Json -InputObject @([ordered]@{ name = 'app.py'; content = $src }) -Depth 3
[IO.File]::WriteAllText((Join-Path $root 'app.json'), $json, (New-Object Text.UTF8Encoding $false))

# 2. Start a small web server on localhost.
$types = @{
  '.html'='text/html; charset=utf-8'; '.js'='text/javascript'; '.mjs'='text/javascript'
  '.css'='text/css'; '.json'='application/json'; '.map'='application/json'
  '.wasm'='application/wasm'; '.whl'='application/octet-stream'; '.zip'='application/zip'
  '.woff2'='font/woff2'; '.otf'='font/otf'; '.txt'='text/plain'; '.md'='text/plain'
  '.py'='text/plain'; '.svg'='image/svg+xml'; '.png'='image/png'; '.ico'='image/x-icon'
}

$listener = $null
foreach ($p in 8765..8775) {
  try {
    $l = New-Object Net.HttpListener
    $l.Prefixes.Add("http://localhost:$p/")
    $l.Start(); $listener = $l; $port = $p; break
  } catch { }
}
if (-not $listener) { Write-Host 'Could not find a free port (8765-8775).'; Read-Host 'Press Enter to close'; exit 1 }

$url = "http://localhost:$port/"
Write-Host "Virtual Muscle Lab (dev copy) is running at $url"
Write-Host 'Only this computer can open it. Close this window to stop it.'
Start-Process $url

$rootFull = [IO.Path]::GetFullPath($root)
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if ($rel -eq '' -or $rel.EndsWith('/')) { $rel += 'index.html' }
    $path = [IO.Path]::GetFullPath((Join-Path $rootFull $rel))
    $res = $ctx.Response
    $res.Headers.Add('Cache-Control', 'no-store')
    if ($path.StartsWith($rootFull) -and (Test-Path $path -PathType Leaf)) {
      $ext = [IO.Path]::GetExtension($path).ToLower()
      $res.ContentType = if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' }
      $bytes = [IO.File]::ReadAllBytes($path)
      $res.ContentLength64 = $bytes.Length
      $res.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $res.StatusCode = 404
    }
  } catch { } finally {
    try { $ctx.Response.OutputStream.Close() } catch { }
  }
}
