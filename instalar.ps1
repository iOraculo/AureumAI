# =====================================================================
# AureumAI - Instalador Interativo para Windows (PT-BR)
# Faz backup automático da pasta AI\USER_AI, copia os arquivos do
# AureumAI e aplica preset de Homúnculo S, política de KS e pacotes
# modulares de táticas.
# =====================================================================

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceUserAI = Join-Path $ScriptDir "USER_AI"
$PresetsDir   = Join-Path $ScriptDir "presets"
$TaticsDir    = Join-Path $PresetsDir "taticas"

function Write-Header($title) {
    Write-Host ""
    Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkYellow
    Write-Host "  $title" -ForegroundColor Yellow
    Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkYellow
}

if (-not (Test-Path $SourceUserAI)) {
    Write-Host "[ERRO] Pasta USER_AI não encontrada em: $ScriptDir" -ForegroundColor Red
    exit 1
}

Write-Header "1. Selecionar Pasta do Ragnarok Online"

$Candidatos = @(
    "C:\Gravity\Ragnarok",
    "C:\Program Files (x86)\Gravity\Ragnarok",
    "C:\Program Files\Gravity\Ragnarok",
    "C:\Ragnarok",
    "D:\Ragnarok",
    "D:\Games\Ragnarok"
) | Where-Object { Test-Path (Join-Path $_ "AI") }

if ($Candidatos.Count -gt 0) {
    Write-Host "Pastas detectadas automaticamente:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $Candidatos.Count; $i++) {
        Write-Host ("  [{0}] {1}" -f ($i + 1), $Candidatos[$i])
    }
    Write-Host "  [0] Informar outro caminho manualmente"
    $escolhaDir = Read-Host "Escolha uma opção (padrão: 1)"
    if ([string]::IsNullOrWhiteSpace($escolhaDir)) { $escolhaDir = "1" }
    if ($escolhaDir -match '^\d+$' -and [int]$escolhaDir -ge 1 -and [int]$escolhaDir -le $Candidatos.Count) {
        $RoPath = $Candidatos[[int]$escolhaDir - 1]
    } else {
        $RoPath = Read-Host "Digite o caminho completo da pasta do Ragnarok Online"
    }
} else {
    Write-Host "Digite o caminho completo da pasta do seu Ragnarok Online" -ForegroundColor Cyan
    Write-Host "Exemplo: C:\Games\MeuServidorRO" -ForegroundColor DarkGray
    $RoPath = Read-Host "Caminho"
}

$RoPath = $RoPath.Trim().Trim('"')
if (-not (Test-Path $RoPath)) {
    Write-Host "[ERRO] Caminho não encontrado: $RoPath" -ForegroundColor Red
    exit 1
}

$AiRoot = Join-Path $RoPath "AI"
if (-not (Test-Path $AiRoot)) {
    New-Item -ItemType Directory -Path $AiRoot | Out-Null
}
$DestUserAI = Join-Path $AiRoot "USER_AI"

# Backup automático se USER_AI já existir
if (Test-Path $DestUserAI) {
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupPath = Join-Path $AiRoot ("USER_AI_backup_" + $Timestamp)
    Write-Host "[OK] Criando backup automático em: $BackupPath" -ForegroundColor Green
    Copy-Item -Path $DestUserAI -Destination $BackupPath -Recurse -Force
} else {
    New-Item -ItemType Directory -Path $DestUserAI | Out-Null
}

Write-Header "2. Escolher Preset de Homúnculo S"
Write-Host "  [1] Dieter MVP (Lava Slide + Cinzas Vulcânicas + Piroclástico) [Padrão]"
Write-Host "  [2] Sera Suporte (Analgésico + Paralisia + Névoa Venenosa)"
Write-Host "  [3] Eira Ofensivo (Eraser Cutter + Xeno Slasher + Overed Boost)"
Write-Host "  [4] Bayeri Tank (Stein Wand + Hailege Star + Fortaleza)"
Write-Host "  [5] Eleanor Combo (Sonic Claw + Silvervein + Midnight Frenzy)"
Write-Host "  [6] Manter H_Config.lua padrão do AureumAI"
$presetOpt = Read-Host "Escolha o preset (1-6, padrão: 1)"
if ([string]::IsNullOrWhiteSpace($presetOpt)) { $presetOpt = "1" }

$PresetMap = @{
    "1" = "Dieter_MVP_Config.lua"
    "2" = "Sera_Suporte_Config.lua"
    "3" = "Eira_Ofensivo_Config.lua"
    "4" = "Bayeri_Tank_Config.lua"
    "5" = "Eleanor_Combo_Config.lua"
}

Write-Header "3. Política de KS (AllowKS)"
Write-Host "  [2] Liberado globalmente - ideal para Servidor Private sem regra anti-KS [Padrão]"
Write-Host "  [1] Liberado apenas na tática padrão (respeita exceções em H_Tactics.lua)"
Write-Host "  [0] Proteção anti-KS ativada (servidores oficiais / com punição de KS)"
$ksOpt = Read-Host "Escolha o modo de KS (0, 1 ou 2, padrão: 2)"
if ($ksOpt -notin @("0", "1", "2")) { $ksOpt = "2" }

Write-Header "4. Pacotes Modulares de Táticas"
Write-Host "  [1] Todos os pacotes de MVP (Cheffênia + BioLab 3/4/5 + Instâncias) [Recomendado]"
Write-Host "  [2] Apenas Cheffênia"
Write-Host "  [3] Apenas BioLab 3, 4 e 5"
Write-Host "  [4] Apenas Instâncias"
Write-Host "  [5] Apenas Farm AFK / UP (Orcs, Formigueiro, Magma 2, Juperos)"
Write-Host "  [6] Nenhum pacote extra (usar somente H_Tactics.lua base)"
$tactOpt = Read-Host "Escolha os pacotes de táticas (1-6, padrão: 1)"
if ([string]::IsNullOrWhiteSpace($tactOpt)) { $tactOpt = "1" }

$SelectedPacks = @()
switch ($tactOpt) {
    "1" { $SelectedPacks = @("Cheffenia_Tactics.lua", "BioLab_Tactics.lua", "Instancias_Tactics.lua") }
    "2" { $SelectedPacks = @("Cheffenia_Tactics.lua") }
    "3" { $SelectedPacks = @("BioLab_Tactics.lua") }
    "4" { $SelectedPacks = @("Instancias_Tactics.lua") }
    "5" { $SelectedPacks = @("Farm_AFK_Tactics.lua") }
    default { $SelectedPacks = @() }
}

Write-Header "5. Instalando Arquivos do AureumAI"

# Copia arquivos principais de USER_AI
Copy-Item -Path (Join-Path $SourceUserAI "*") -Destination $DestUserAI -Recurse -Force
Write-Host "[OK] Arquivos principais copiados para $DestUserAI" -ForegroundColor Green

# Garante pasta data\ para telemetria e amizade automática
$DataDir = Join-Path $DestUserAI "data"
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir | Out-Null
}

# Aplica preset escolhido
$HConfigPath = Join-Path $DestUserAI "H_Config.lua"
if ($PresetMap.ContainsKey($presetOpt)) {
    $PresetSrc = Join-Path $PresetsDir $PresetMap[$presetOpt]
    if (Test-Path $PresetSrc) {
        Copy-Item -Path $PresetSrc -Destination $HConfigPath -Force
        Write-Host "[OK] Preset aplicado: $($PresetMap[$presetOpt])" -ForegroundColor Green
    }
}

# Aplica política AllowKS em H_Config.lua e M_Config.lua
foreach ($cfgName in @("H_Config.lua", "M_Config.lua")) {
    $cfgPath = Join-Path $DestUserAI $cfgName
    if (Test-Path $cfgPath) {
        $content = Get-Content -Path $cfgPath -Raw -Encoding UTF8
        if ($content -match '(?m)^AllowKS\s*=\s*-?\d+') {
            $content = [regex]::Replace($content, '(?m)^AllowKS\s*=\s*-?\d+', "AllowKS                  = $ksOpt")
        } else {
            $content = "AllowKS                  = $ksOpt`r`n" + $content
        }
        [System.IO.File]::WriteAllText($cfgPath, $content, (New-Object System.Text.UTF8Encoding($false)))
    }
}
Write-Host "[OK] Política AllowKS = $ksOpt aplicada em H_Config.lua e M_Config.lua" -ForegroundColor Green

# Instala e vincula pacotes de táticas selecionados
if ($SelectedPacks.Count -gt 0 -and (Test-Path $TaticsDir)) {
    $DestTatics = Join-Path $DestUserAI "taticas"
    if (-not (Test-Path $DestTatics)) {
        New-Item -ItemType Directory -Path $DestTatics | Out-Null
    }
    $HTacticsPath = Join-Path $DestUserAI "H_Tactics.lua"
    $tactContent = Get-Content -Path $HTacticsPath -Raw -Encoding UTF8
    $dofileBlock = "`r`n-- Pacotes modulares instalados pelo AureumAI`r`n"
    foreach ($pack in $SelectedPacks) {
        $packSrc = Join-Path $TaticsDir $pack
        if (Test-Path $packSrc) {
            Copy-Item -Path $packSrc -Destination (Join-Path $DestTatics $pack) -Force
            $dofileBlock += "dofile(`"./AI/USER_AI/taticas/$pack`")`r`n"
            Write-Host "[OK] Pacote de táticas instalado: $pack" -ForegroundColor Green
        }
    }
    $tactContent = $tactContent.TrimEnd() + "`r`n" + $dofileBlock
    [System.IO.File]::WriteAllText($HTacticsPath, $tactContent, (New-Object System.Text.UTF8Encoding($false)))
}

# Verifica arquivos base do AzzyAI 1.56
Write-Header "6. Verificação da Base AzzyAI 1.56"
$BaseFiles = @("AI.lua", "Const_.lua", "AzzyUtil.lua", "Defaults.lua", "H_SkillList.lua")
$Missing = @()
foreach ($f in $BaseFiles) {
    if (-not (Test-Path (Join-Path $DestUserAI $f))) {
        $Missing += $f
    }
}

if ($Missing.Count -gt 0) {
    Write-Host "[AVISO] Os seguintes arquivos base do AzzyAI 1.56 não foram encontrados em $DestUserAI :" -ForegroundColor Yellow
    foreach ($m in $Missing) {
        Write-Host "  - $m" -ForegroundColor Yellow
    }
    Write-Host "Instale primeiro o pacote base do AzzyAI 1.56 em AI\USER_AI e execute este instalador novamente." -ForegroundColor Yellow
} else {
    Write-Host "[OK] Todos os arquivos base do AzzyAI 1.56 estão presentes!" -ForegroundColor Green
}

Write-Header "Instalação Concluída!"
Write-Host "No jogo, digite /hoai para ativar a IA customizada do Homúnculo (e /merai para Assistente)." -ForegroundColor Cyan
Write-Host "Dica: abra docs\index.html no navegador para personalizar tudo visualmente." -ForegroundColor DarkGray
