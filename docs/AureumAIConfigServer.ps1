# =====================================================================
# AureumAI - Servidor Local do Configurador Visual (Salvamento Direto)
# Salva H_Config.lua, H_Tactics.lua, M_Config.lua e M_Tactics.lua
# diretamente na pasta AI\USER_AI informada na instalação.
# Escuta apenas em 127.0.0.1 (sem precisar de permissão de Administrador).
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
$TargetDir = $TargetDir.Trim().Trim('"').TrimEnd('\')

$HtmlPath = [System.IO.Path]::Combine($TargetDir, "AureumAIConfig.html")
if (-not [System.IO.File]::Exists($HtmlPath)) {
    Write-Host "[ERRO] AureumAIConfig.html não encontrado em: $TargetDir" -ForegroundColor Red
    exit 1
}

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$AllowedFiles = @("H_Config.lua", "H_Tactics.lua", "M_Config.lua", "M_Tactics.lua")

function Send-HttpResponse($Stream, [int]$StatusCode, [string]$StatusText, [string]$ContentType, [byte[]]$BodyBytes) {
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

$Listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
$Listener.Start()
$Port = $Listener.LocalEndpoint.Port
$Url  = "http://127.0.0.1:$Port/"

Write-Host "====================================================================" -ForegroundColor DarkYellow
Write-Host "  AureumAI - Configurador Visual com Salvamento Direto" -ForegroundColor Yellow
Write-Host "====================================================================" -ForegroundColor DarkYellow
Write-Host "  Pasta AI\USER_AI : $TargetDir" -ForegroundColor Green
Write-Host "  Endereço local   : $Url" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Mantenha esta janela aberta enquanto usa o Configurador no navegador." -ForegroundColor Gray
Write-Host "  Quando terminar de salvar, basta fechar esta janela." -ForegroundColor Gray
Write-Host ""

Start-Process $Url

try {
    while ($true) {
        $Client = $Listener.AcceptTcpClient()
        try {
            $Client.ReceiveTimeout = 5000
            $Client.SendTimeout = 5000
            $Stream = $Client.GetStream()

            $ms = New-Object System.IO.MemoryStream
            $tmp = New-Object byte[] 8192
            $headerEnd = -1

            while ($headerEnd -lt 0) {
                $read = $Stream.Read($tmp, 0, $tmp.Length)
                if ($read -le 0) { break }
                $ms.Write($tmp, 0, $read)
                $curBytes = $ms.ToArray()
                $headerEnd = Find-HeaderEnd $curBytes $curBytes.Length
                if ($curBytes.Length -gt 65536) { break }
            }

            if ($headerEnd -lt 0) {
                $ms.Dispose()
                continue
            }

            $allBytes = $ms.ToArray()
            $headerText = [System.Text.Encoding]::ASCII.GetString($allBytes, 0, $headerEnd)
            $headerLines = $headerText -split "`r`n"
            $reqParts = $headerLines[0] -split " "
            $method = $reqParts[0].ToUpperInvariant()
            $path = if ($reqParts.Length -ge 2) { ($reqParts[1] -split "\?")[0] } else { "/" }

            $contentLength = 0
            foreach ($line in $headerLines) {
                if ($line -match '^Content-Length:\s*(\d+)$') {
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
                $read = $Stream.Read($tmp, 0, $need)
                if ($read -le 0) { break }
                $bodyMs.Write($tmp, 0, $read)
            }
            $bodyText = if ($bodyMs.Length -gt 0) { $Utf8NoBom.GetString($bodyMs.ToArray()) } else { "" }
            $bodyMs.Dispose()
            $ms.Dispose()

            if ($method -eq "GET" -and ($path -eq "/" -or $path -eq "/index.html" -or $path -eq "/AureumAIConfig.html")) {
                $htmlBytes = [System.IO.File]::ReadAllBytes($HtmlPath)
                Send-HttpResponse $Stream 200 "OK" "text/html; charset=utf-8" $htmlBytes
            } elseif ($method -eq "GET" -and $path -eq "/api/info") {
                $infoJson = (@{ ok = $true; dir = $TargetDir } | ConvertTo-Json -Compress)
                Send-HttpResponse $Stream 200 "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($infoJson))
            } elseif ($method -eq "POST" -and $path -eq "/api/save") {
                $payload = $bodyText | ConvertFrom-Json
                $saved = @()
                foreach ($f in @($payload.files)) {
                    $fname = [string]$f.name
                    if ($AllowedFiles -contains $fname) {
                        $outFile = [System.IO.Path]::Combine($TargetDir, $fname)
                        [System.IO.File]::WriteAllText($outFile, [string]$f.content, $Utf8NoBom)
                        $saved += $fname
                        Write-Host ("  [SALVO] {0} -> {1}" -f $fname, $outFile) -ForegroundColor Green
                    }
                }
                if ($saved.Count -gt 0) {
                    $respJson = (@{ ok = $true; saved = $saved; dir = $TargetDir } | ConvertTo-Json -Compress)
                    Send-HttpResponse $Stream 200 "OK" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($respJson))
                } else {
                    $errJson = '{"ok":false,"error":"Nenhum arquivo permitido recebido."}'
                    Send-HttpResponse $Stream 400 "Bad Request" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($errJson))
                }
            } else {
                $notFound = [System.Text.Encoding]::UTF8.GetBytes("Not Found")
                Send-HttpResponse $Stream 404 "Not Found" "text/plain; charset=utf-8" $notFound
            }
        } catch {
            try {
                $errMsg = '{"ok":false,"error":"Erro interno ao salvar."}'
                Send-HttpResponse $Client.GetStream() 500 "Internal Server Error" "application/json; charset=utf-8" ($Utf8NoBom.GetBytes($errMsg))
            } catch {}
        } finally {
            try { $Client.Close() } catch {}
        }
    }
} finally {
    $Listener.Stop()
}
