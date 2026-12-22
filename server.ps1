$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 8734
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
$mime = @{
  ".html"="text/html; charset=utf-8"; ".css"="text/css"; ".js"="text/javascript"
  ".webp"="image/webp"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"
  ".svg"="image/svg+xml"; ".ico"="image/x-icon"; ".mp4"="video/mp4"; ".webm"="video/webm"
}
$handler = {
  param($root, $mime, $ctx)
  $fs = $null
  try {
    $req = $ctx.Request; $resp = $ctx.Response
    $urlPath = $req.Url.AbsolutePath
    if($urlPath -eq "/"){ $urlPath = "/index.html" }
    $rel = $urlPath.TrimStart('/').Replace('/','\')
    $file = Join-Path $root $rel
    if(-not (Test-Path -LiteralPath $file -PathType Leaf)){
      $resp.StatusCode = 404
      $buf = [Text.Encoding]::UTF8.GetBytes("Not found")
      $resp.ContentLength64 = $buf.Length
      $resp.OutputStream.Write($buf,0,$buf.Length)
      $resp.OutputStream.Close()
      return
    }
    $ext = [IO.Path]::GetExtension($file).ToLower()
    $ct = $mime[$ext]; if(-not $ct){ $ct = "application/octet-stream" }
    $len = (Get-Item -LiteralPath $file).Length
    $resp.Headers.Add("Accept-Ranges","bytes")
    $resp.ContentType = $ct
    $start = 0; $end = $len - 1
    $range = $req.Headers["Range"]
    if($range -and $range -match '^bytes=(\d*)-(\d*)$'){
      if($Matches[1] -ne ''){ $start = [long]$Matches[1] }
      if($Matches[2] -ne ''){ $end = [long]$Matches[2] }
      if($end -ge $len){ $end = $len - 1 }
      if($start -gt $end -or $start -ge $len){
        $resp.StatusCode = 416
        $resp.Headers.Add("Content-Range","bytes */$len")
        $resp.OutputStream.Close()
        return
      }
      $resp.StatusCode = 206
      $resp.Headers.Add("Content-Range","bytes $start-$end/$len")
    } else {
      $resp.StatusCode = 200
    }
    $count = $end - $start + 1
    $resp.ContentLength64 = $count
    if($req.HttpMethod -eq "HEAD"){ $resp.OutputStream.Close(); return }
    $fs = [IO.File]::OpenRead($file)
    if($start -gt 0){ [void]$fs.Seek($start,[IO.SeekOrigin]::Begin) }
    $buffer = New-Object byte[] 65536
    $remaining = $count
    while($remaining -gt 0){
      $read = $fs.Read($buffer,0,[Math]::Min($buffer.Length,$remaining))
      if($read -le 0){ break }
      $resp.OutputStream.Write($buffer,0,$read)
      $remaining -= $read
    }
    $resp.OutputStream.Close()
  } catch {
    try { $ctx.Response.OutputStream.Close() } catch {}
  } finally {
    if($fs){ $fs.Dispose() }
  }
}
$pool = [runspacefactory]::CreateRunspacePool(4, 24)
$pool.Open()
$pending = New-Object System.Collections.ArrayList
Write-Host "Serving $root at http://localhost:$port/"
while($listener.IsListening){
  try { $ctx = $listener.GetContext() } catch { break }
  for($i=$pending.Count-1; $i-ge 0; $i--){
    if($pending[$i].AsyncHandle.IsCompleted){ $pending.RemoveAt($i) }
  }
  $ps = [powershell]::Create().AddScript($handler).AddArgument($root).AddArgument($mime).AddArgument($ctx)
  $ps.RunspacePool = $pool
  $handle = $ps.BeginInvoke()
  [void]$pending.Add([pscustomobject]@{ PS=$ps; AsyncHandle=$handle })
}
