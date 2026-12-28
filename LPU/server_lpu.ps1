param(
    [int]$Port = 8001
)

$ErrorActionPreference = "Stop"
$BaseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $BaseDir) { $BaseDir = (Get-Location).Path }
$DbPath = Join-Path $BaseDir "database_lpu.json"
$IndexPath = Join-Path $BaseDir "index.html"

if (-not (Test-Path $DbPath)) {
    "[]" | Out-File -FilePath $DbPath -Encoding UTF8
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try {
    $listener.Prefixes.Add("http://+:$Port/")
} catch {}

try {
    $listener.Start()
} catch {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:$Port/")
    $listener.Start()
}

Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  SERVER WEB KONTROL INVOICE PT LINDU PUTRA UTAMA AKTIF" -ForegroundColor Green
Write-Host "  Akses Lokal : http://localhost:$Port" -ForegroundColor Yellow
Write-Host "  Folder      : $BaseDir" -ForegroundColor Gray
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "Jangan tutup jendela ini selama aplikasi web digunakan." -ForegroundColor White

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        $path = $request.Url.AbsolutePath

        $response.Headers.Add("Access-Control-Allow-Origin", "*")
        $response.Headers.Add("Cache-Control", "no-store, no-cache, must-revalidate")

        if ($path -eq "/" -or $path -eq "/index.html") {
            if (Test-Path $IndexPath) {
                $bytes = [System.IO.File]::ReadAllBytes($IndexPath)
                $response.ContentType = "text/html; charset=utf-8"
                $response.ContentLength64 = $bytes.Length
                $response.OutputStream.Write($bytes, 0, $bytes.Length)
            } else {
                $msg = [System.Text.Encoding]::UTF8.GetBytes("File index.html tidak ditemukan di $BaseDir")
                $response.StatusCode = 404
                $response.OutputStream.Write($msg, 0, $msg.Length)
            }
        }
        elseif ($path -eq "/api/data" -and $request.HttpMethod -eq "GET") {
            $json = Get-Content -Path $DbPath -Raw -Encoding UTF8
            if ([string]::IsNullOrWhiteSpace($json)) { $json = "[]" }
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
            $response.ContentType = "application/json; charset=utf-8"
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        }
        elseif ($path -eq "/api/save" -and $request.HttpMethod -eq "POST") {
            $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
            $body = $reader.ReadToEnd()
            [System.IO.File]::WriteAllText($DbPath, $body, [System.Text.Encoding]::UTF8)
            $res = [System.Text.Encoding]::UTF8.GetBytes('{"status":"ok"}')
            $response.ContentType = "application/json; charset=utf-8"
            $response.ContentLength64 = $res.Length
            $response.OutputStream.Write($res, 0, $res.Length)
        }
        elseif ($path -eq "/api/export" -and $request.HttpMethod -eq "POST") {
            $reader = New-Object System.IO.StreamReader($request.InputStream, [System.Text.Encoding]::UTF8)
            $csvBody = $reader.ReadToEnd()
            $stamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $fileName = "Export_Kontrol_Invoice_LPU_$stamp.csv"
            $exportPath = Join-Path $BaseDir $fileName
            $utf8Bom = New-Object System.Text.UTF8Encoding($true)
            [System.IO.File]::WriteAllText($exportPath, $csvBody, $utf8Bom)
            Write-Host "[EXPORT] File tersimpan: $fileName" -ForegroundColor Green
            $resJson = "{`"status`":`"ok`",`"file`":`"$fileName`"}"
            $res = [System.Text.Encoding]::UTF8.GetBytes($resJson)
            $response.ContentType = "application/json; charset=utf-8"
            $response.ContentLength64 = $res.Length
            $response.OutputStream.Write($res, 0, $res.Length)
        }
        else {
            $response.StatusCode = 404
        }
        $response.Close()
    } catch {
        try { $context.Response.Close() } catch {}
    }
}
