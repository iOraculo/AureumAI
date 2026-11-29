# =====================================================================
# AureumAI - Servidor Local do Configurador Visual (Salvamento Direto)
# Salva H_Config.lua, H_Tactics.lua, M_Config.lua e M_Tactics.lua
# diretamente na pasta AI\USER_AI informada na instalação.
# Usa HttpListener (http://localhost:<porta>/) com fallback automático
# para TcpListener (funciona sem Administrador em qualquer Windows).
# =====================================================================

param(
    [string]$TargetDir = ""
)

$ErrorActionPreference = "Stop"
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    $TargetDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$TargetDir = [System.IO.Path]::GetFullPath($TargetDir.Trim().Trim('"')).TrimEnd('\')

$HtmlPath = [System.IO.Path]::Combine($TargetDir, "AureumAIConfig.html")
if (-not [System.IO.File]::Exists($HtmlPath)) {
    Write-Host "[ERRO] AureumAIConfig.html não encontrado em: $TargetDir" -ForegroundColor Red
    Read-Host "Pressione ENTER para sair"
    exit 1
}

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$AllowedFiles = @("H_Config.lua", "H_Tactics.lua", "M_Config.lua", "M_Tactics.lua")
$PreferredPort = 47891
$ProfilesFile = [System.IO.Path]::Combine($TargetDir, "AureumAI_Profiles.json")

function Get-FreePort {
    $probe = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
    $probe.Start()
    $p = $probe.LocalEndpoint.Port
    $probe.Stop()
    return $p
}

function Get-PreferredOrFreePort([int]$Preferred) {
    try {
        $probe = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Preferred)
        $probe.Start()
        $probe.Stop()
        return $Preferred
    } catch {
        return (Get-FreePort)
    }
}

function Test-ExistingServerForDir([int]$Port) {
    try {
        $wc = New-Object System.Net.WebClient
        $wc.Encoding = $Utf8NoBom
        $raw = $wc.DownloadString("http://localhost:$Port/api/info")
        $wc.Dispose()
        if ($raw) {
            $info = $raw | ConvertFrom-Json
            if ($info -and $info.ok -and $info.dir) {
                $existingDir = [System.IO.Path]::GetFullPath(([string]$info.dir).Trim()).TrimEnd('\')
                if ([string]::Equals($existingDir, $TargetDir, [System.StringComparison]::OrdinalIgnoreCase)) {
                    return $true
                }
            }
        }
    } catch {}
    return $false
}

function Read-ProfilesJsonBytes {
    if ([System.IO.File]::Exists($ProfilesFile)) {
        try {
            $raw = [System.IO.File]::ReadAllText($ProfilesFile, $Utf8NoBom)
            if (-not [string]::IsNullOrWhiteSpace($raw)) {
                $null = $raw | ConvertFrom-Json
                return $Utf8NoBom.GetBytes($raw)
            }
        } catch {
            Write-Host ("  [AVISO] AureumAI_Profiles.json inválido; usando lista vazia: " + $_.Exception.Message) -ForegroundColor Yellow
        }
    }
    return $Utf8NoBom.GetBytes('{"version":1,"activeProfile":"","profiles":[]}')
}

function Save-ProfilesJsonBytes([byte[]]$Bytes) {
    if ($null -eq $Bytes -or $Bytes.Length -eq 0) {
        return $false
    }
    $text = $Utf8NoBom.GetString($Bytes)
    $null = $text | ConvertFrom-Json
    if ([System.IO.File]::Exists($ProfilesFile)) {
        try {
            $attrs = [System.IO.File]::GetAttributes($ProfilesFile)
            if (($attrs -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
                [System.IO.File]::SetAttributes($ProfilesFile, ($attrs -bxor [System.IO.FileAttributes]::ReadOnly))
            }
        } catch {}
    }
    $tmpFile = $ProfilesFile + ".tmp"
    [System.IO.File]::WriteAllBytes($tmpFile, $Bytes)
    [System.IO.File]::Copy($tmpFile, $ProfilesFile, $true)
    try { [System.IO.File]::Delete($tmpFile) } catch {}
    $ts = Get-Date -Format "HH:mm:ss"
    Write-Host ("  [{0}] PERFIS SALVOS: AureumAI_Profiles.json ({1} bytes)" -f $ts, $Bytes.Length) -ForegroundColor Cyan
    return $true
}

function Save-AllowedFile([string]$FileName, [byte[]]$Bytes) {
    if ($AllowedFiles -notcontains $FileName) {
        return $null
    }
    $outFile = [System.IO.Path]::Combine($TargetDir, $FileName)
    if ([System.IO.File]::Exists($outFile)) {
        try {
            $attrs = [System.IO.File]::GetAttributes($outFile)
            if (($attrs -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
                [System.IO.File]::SetAttributes($outFile, ($attrs -bxor [System.IO.FileAttributes]::ReadOnly))
            }
        } catch {}
    }
    [System.IO.File]::WriteAllBytes($outFile, $Bytes)
    $ts = Get-Date -Format "HH:mm:ss"
    Write-Host ("  [{0}] SALVO: {1} ({2} bytes) -> {3}" -f $ts, $FileName, $Bytes.Length, $outFile) -ForegroundColor Green
    return $outFile
}

function Get-QueryParam([string]$RawUrl, [string]$ParamName) {
    $qIdx = $RawUrl.IndexOf("?")
    if ($qIdx -lt 0) { return "" }
    $query = $RawUrl.Substring($qIdx + 1)
    foreach ($part in ($query -split "&")) {
        $kv = $part -split "=", 2
        if ($kv.Length -eq 2 -and $kv[0] -eq $ParamName) {
            return [System.Uri]::UnescapeDataString($kv[1])
        }
    }
    return ""
}

function Print-Banner([string]$Url, [string]$ModeName) {
    Write-Host "====================================================================" -ForegroundColor DarkYellow
    Write-Host "  AureumAI - Configurador Visual com Salvamento Direto" -ForegroundColor Yellow
    Write-Host "====================================================================" -ForegroundColor DarkYellow
    Write-Host "  Pasta AI\USER_AI : $TargetDir" -ForegroundColor Green
    Write-Host "  Endereço local   : $Url ($ModeName)" -ForegroundColor Cyan
    Write-Host "  Perfis em disco  : AureumAI_Profiles.json" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Mantenha esta janela aberta enquanto usa o Configurador no navegador." -ForegroundColor Gray
    Write-Host "  Ao clicar em Salvar no navegador, os arquivos serão gravados direto acima!" -ForegroundColor Gray
    Write-Host ""
}

# =====================================================================
# MODO 1 (PREFERENCIAL): System.Net.HttpListener (http://localhost:<porta>/)
# Gerenciado pelo http.sys do Windows: multi-conexão, imune a preconnect
# =====================================================================
function Start-WithHttpListener {
    $port = Get-PreferredOrFreePort $PreferredPort
    $prefix = "http://localhost:$port/"
    $http = New-Object System.Net.HttpListener
    $http.Prefixes.Add($prefix)
    $http.Start()

    Print-Banner $prefix "HttpListener"
    Start-Process $prefix

    try {
        while ($http.IsListening) {
            $ctx = $null
            try {
                $ctx = $http.GetContext()
            } catch {
                if (-not $http.IsListening) { break }
                Start-Sleep -Milliseconds 100
                continue
            }
            $req = $ctx.Request
            $res = $ctx.Response
            try {
                $res.KeepAlive = $false
                $method = $req.HttpMethod.ToUpperInvariant()
                $path = $req.Url.AbsolutePath
                $res.Headers.Add("Cache-Control", "no-store")

                if ($method -eq "GET" -and ($path -eq "/" -or $path -eq "/index.html" -or $path -eq "/AureumAIConfig.html")) {
                    $bytes = [System.IO.File]::ReadAllBytes($HtmlPath)
                    $res.StatusCode = 200
                    $res.ContentType = "text/html; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } elseif ($method -eq "GET" -and $path -eq "/api/info") {
                    $json = (@{ ok = $true; dir = $TargetDir; profilesSupported = $true; port = $port } | ConvertTo-Json -Compress)
                    $bytes = $Utf8NoBom.GetBytes($json)
                    $res.StatusCode = 200
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } elseif ($method -eq "GET" -and $path -eq "/api/profiles") {
                    $bytes = Read-ProfilesJsonBytes
                    $res.StatusCode = 200
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } elseif ($method -eq "POST" -and $path -eq "/api/profiles") {
                    $ms = New-Object System.IO.MemoryStream
                    $req.InputStream.CopyTo($ms)
                    $bodyBytes = $ms.ToArray()
                    $ms.Dispose()
                    if (Save-ProfilesJsonBytes $bodyBytes) {
                        $json = (@{ ok = $true; file = "AureumAI_Profiles.json"; dir = $TargetDir; bytes = $bodyBytes.Length } | ConvertTo-Json -Compress)
                        $bytes = $Utf8NoBom.GetBytes($json)
                        $res.StatusCode = 200
                    } else {
                        $bytes = $Utf8NoBom.GetBytes('{"ok":false,"error":"JSON de perfis inválido."}')
                        $res.StatusCode = 400
                    }
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } elseif ($method -eq "POST" -and $path -eq "/api/save-file") {
                    $fname = Get-QueryParam $req.RawUrl "name"
                    $ms = New-Object System.IO.MemoryStream
                    $req.InputStream.CopyTo($ms)
                    $bodyBytes = $ms.ToArray()
                    $ms.Dispose()
                    $savedPath = Save-AllowedFile $fname $bodyBytes
                    if ($savedPath) {
                        $json = (@{ ok = $true; file = $fname; dir = $TargetDir; bytes = $bodyBytes.Length } | ConvertTo-Json -Compress)
                        $bytes = $Utf8NoBom.GetBytes($json)
                        $res.StatusCode = 200
                    } else {
                        $bytes = $Utf8NoBom.GetBytes('{"ok":false,"error":"Arquivo não permitido."}')
                        $res.StatusCode = 400
                    }
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } elseif ($method -eq "POST" -and $path -eq "/api/save") {
                    $sr = New-Object System.IO.StreamReader($req.InputStream, $Utf8NoBom)
                    $bodyText = $sr.ReadToEnd()
                    $sr.Dispose()
                    $payload = $bodyText | ConvertFrom-Json
                    $saved = @()
                    foreach ($f in @($payload.files)) {
                        $fname = [string]$f.name
                        $fbytes = $Utf8NoBom.GetBytes([string]$f.content)
                        if (Save-AllowedFile $fname $fbytes) { $saved += $fname }
                    }
                    $json = (@{ ok = ($saved.Count -gt 0); saved = $saved; dir = $TargetDir } | ConvertTo-Json -Compress)
                    $bytes = $Utf8NoBom.GetBytes($json)
                    $res.StatusCode = 400
                    if ($saved.Count -gt 0) { $res.StatusCode = 200 }
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                } else {
                    $bytes = $Utf8NoBom.GetBytes("Not Found")
                    $res.StatusCode = 404
                    $res.ContentType = "text/plain; charset=utf-8"
                    $res.ContentLength64 = $bytes.Length
                    $res.OutputStream.Write($bytes, 0, $bytes.Length)
                }
            } catch {
                Write-Host ("  [ERRO] " + $_.Exception.Message) -ForegroundColor Red
                try {
                    $errBytes = $Utf8NoBom.GetBytes((@{ ok = $false; error = $_.Exception.Message } | ConvertTo-Json -Compress))
                    $res.StatusCode = 500
                    $res.ContentType = "application/json; charset=utf-8"
                    $res.ContentLength64 = $errBytes.Length
                    $res.OutputStream.Write($errBytes, 0, $errBytes.Length)
                } catch {}
            } finally {
                try { $res.OutputStream.Flush() } catch {}
                try { $res.OutputStream.Close() } catch {}
                try { $res.Close() } catch {}
            }
        }
    } finally {
        try { $http.Stop() } catch {}
        try { $http.Close() } catch {}
    }
}

# =====================================================================
# MODO 2 (FALLBACK): TcpListener com Poll rápido (descarta preconnect ocioso)
# =====================================================================
function Send-TcpHttpResponse($Stream, [int]$StatusCode, [string]$StatusText, [string]$ContentType, [byte[]]$BodyBytes) {
    $headerStr = "HTTP/1.1 $StatusCode $StatusText`r`n" +
                 "Content-Type: $ContentType`r`n" +
                 "Content-Length: $($BodyBytes.Length)`r`n" +
                 "Cache-Control: no-store`r`n" +
                 "Connection: close`r`n`r`n"
    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headerStr)
    $Stream.Write($headerBytes, 0, $headerBytes.Length)
    if ($BodyBytes.Length -gt 0) {
        $Stream.Write($BodyBytes, 0, $BodyBytes.Length)
    }
    $Stream.Flush()
}

function Find-HeaderEnd([byte[]]$Buf, [int]$Len) {
    for ($i = 0; $i -le ($Len - 4); $i++) {
        if ($Buf[$i] -eq 13 -and $Buf[$i + 1] -eq 10 -and $Buf[$i + 2] -eq 13 -and $Buf[$i + 3] -eq 10) {
            return $i
        }
    }
    return -1
}

function Start-WithTcpListener {
    $desiredPort = Get-PreferredOrFreePort $PreferredPort
    $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $desiredPort)
    $listener.Start()
    $port = $listener.LocalEndpoint.Port
    $url  = "http://localhost:$port/"

    Print-Banner $url "TcpListener"
    Start-Process $url

    try {
        while ($true) {
            $client = $listener.AcceptTcpClient()
            try {
                # Descarta conexões especulativas (preconnect) vazias em 500ms sem travar o servidor
                if (-not $client.Client.Poll(500000, [System.Net.Sockets.SelectMode]::SelectRead)) {
                    continue
                }
                if ($client.Available -le 0) {
                    continue
                }
                $client.ReceiveTimeout = 3000
                $client.SendTimeout = 3000
                $stream = $client.GetStream()

                $ms = New-Object System.IO.MemoryStream
                $tmp = New-Object byte[] 8192
                $headerEnd = -1
                while ($headerEnd -lt 0) {
                    $read = $stream.Read($tmp, 0, $tmp.Length)
                    if ($read -le 0) { break }
                    $ms.Write($tmp, 0, $read)
                    $curBytes = $ms.ToArray()
                    $headerEnd = Find-HeaderEnd $curBytes $curBytes.Length
                    if ($curBytes.Length -gt 65536) { break }
                }
                if ($headerEnd -lt 0) { $ms.Dispose(); continue }

                $allBytes = $ms.ToArray()
                $headerText = [System.Text.Encoding]::ASCII.GetString($allBytes, 0, $headerEnd)
                $headerLines = $headerText -split "`r`n"
                $reqParts = $headerLines[0] -split " "
                $method = $reqParts[0].ToUpperInvariant()
                $rawUrl = if ($reqParts.Length -ge 2) { $reqParts[1] } else { "/" }
                $path = ($rawUrl -split "\?")[0]

                $contentLength = 0
                foreach ($line in $headerLines) {
                    if ($line -match '^\s*Content-Length:\s*(\d+)\s*$') {
                        $contentLength = [int]$Matches[1]
                    }
                }

                $bodyStart = $headerEnd + 4
                $bodyMs = New-Object System.IO.MemoryStream
                if ($allBytes.Length -gt $bodyStart) {
                    $bodyMs.Write($allBytes, $bodyStart, $allBytes.Length - $bodyStart)
                }
                while ($bodyMs.Length -lt $contentLength) {
                    $need = [Math]::Min($tmp.Length, $contentLength - [int]$bodyMs.Length)
                    $read = $stream.Read($tmp, 0, $need)
                    if ($read -le 0) { break }
                    $bodyMs.Write($tmp, 0, $read)
                }
                $bodyBytes = $bodyMs.ToArray()
                $bodyMs.Dispose()
                $ms.Dispose()

                if ($method -eq "GET" -and ($path -eq "/" -or $path -eq "/index.html" -or $path -eq "/AureumAIConfig.html")) {
                    Send-TcpHttpResponse $stream 200 "OK" "text/html; charset=utf-8" ([System.IO.File]::ReadAllBytes($HtmlPath))
                } elseif ($method -eq "GET" -and $path -eq "/api/info") {
                    $json = (@{ ok = $true; dir = $TargetDir; profilesSupported = $true; port = $port } | ConvertTo-Json -Compress)
                    Send-TcpHttpResponse $stream 200 "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($json))
                } elseif ($method -eq "GET" -and $path -eq "/api/profiles") {
                    Send-TcpHttpResponse $stream 200 "OK" "application/json; charset=utf-8" (Read-ProfilesJsonBytes)
                } elseif ($method -eq "POST" -and $path -eq "/api/profiles") {
                    if (Save-ProfilesJsonBytes $bodyBytes) {
                        $json = (@{ ok = $true; file = "AureumAI_Profiles.json"; dir = $TargetDir; bytes = $bodyBytes.Length } | ConvertTo-Json -Compress)
                        Send-TcpHttpResponse $stream 200 "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($json))
                    } else {
                        Send-TcpHttpResponse $stream 400 "Bad Request" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes('{"ok":false,"error":"JSON de perfis inválido."}'))
                    }
                } elseif ($method -eq "POST" -and $path -eq "/api/save-file") {
                    $fname = Get-QueryParam $rawUrl "name"
                    if (Save-AllowedFile $fname $bodyBytes) {
                        $json = (@{ ok = $true; file = $fname; dir = $TargetDir; bytes = $bodyBytes.Length } | ConvertTo-Json -Compress)
                        Send-TcpHttpResponse $stream 200 "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($json))
                    } else {
                        Send-TcpHttpResponse $stream 400 "Bad Request" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes('{"ok":false,"error":"Arquivo não permitido."}'))
                    }
                } elseif ($method -eq "POST" -and $path -eq "/api/save") {
                    $bodyText = if ($bodyBytes.Length -gt 0) { $Utf8NoBom.GetString($bodyBytes) } else { "" }
                    $payload = $bodyText | ConvertFrom-Json
                    $saved = @()
                    foreach ($f in @($payload.files)) {
                        $fname = [string]$f.name
                        $fbytes = $Utf8NoBom.GetBytes([string]$f.content)
                        if (Save-AllowedFile $fname $fbytes) { $saved += $fname }
                    }
                    $json = (@{ ok = ($saved.Count -gt 0); saved = $saved; dir = $TargetDir } | ConvertTo-Json -Compress)
                    $statusCode = 400
                    if ($saved.Count -gt 0) { $statusCode = 200 }
                    Send-TcpHttpResponse $stream $statusCode "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($json))
                } else {
                    Send-TcpHttpResponse $stream 404 "Not Found" "text/plain; charset=utf-8" ($Utf8NoBom.GetBytes("Not Found"))
                }
            } catch {
                Write-Host ("  [ERRO] " + $_.Exception.Message) -ForegroundColor Red
            } finally {
                try { $client.Close() } catch {}
            }
        }
    } finally {
        $listener.Stop()
    }
}

if (Test-ExistingServerForDir $PreferredPort) {
    $existingUrl = "http://localhost:$PreferredPort/"
    Write-Host "[OK] Configurador já está em execução em $existingUrl — abrindo no navegador..." -ForegroundColor Green
    Start-Process $existingUrl
    exit 0
}

try {
    Start-WithHttpListener
} catch {
    Write-Host "[AVISO] HttpListener indisponível ($($_.Exception.Message)); iniciando modo TcpListener..." -ForegroundColor Yellow
    Start-WithTcpListener
}
