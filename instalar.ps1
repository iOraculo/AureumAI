# =====================================================================
# AureumAI - Instalador Interativo para Windows (PT-BR)
# Faz backup automático da pasta AI\USER_AI, copia os arquivos do
# AureumAI e aplica preset de Homúnculo (Transclasse ou S), política
# de KS e pacotes modulares de táticas.
# Compatível com Windows PowerShell 5.1 e PowerShell 7+.
# =====================================================================

$ErrorActionPreference = "Stop"
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
} catch {}

$ScriptDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceUserAI = [System.IO.Path]::Combine($ScriptDir, "USER_AI")
$PresetsDir   = [System.IO.Path]::Combine($ScriptDir, "presets")
$TaticsDir    = [System.IO.Path]::Combine($PresetsDir, "taticas")

function Write-Header($title) {
    Write-Host ""
    Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkYellow
    Write-Host "  $title" -ForegroundColor Yellow
    Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkYellow
}

function Select-FolderDialog {
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $dialog.Description = "Selecione a pasta principal do seu Ragnarok Online"
        $dialog.ShowNewFolderButton = $false
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            return $dialog.SelectedPath
        }
    } catch {}
    return $null
}

if (-not [System.IO.Directory]::Exists($SourceUserAI)) {
    Write-Host "[ERRO] Pasta USER_AI não encontrada em: $ScriptDir" -ForegroundColor Red
    exit 1
}

Write-Header "1. Selecionar Pasta do Ragnarok Online"

# Detecta pastas comuns do RO em todas as unidades existentes (sem erro em unidades ausentes)
$SubPastasComuns = @(
    "Gravity\Ragnarok",
    "Program Files (x86)\Gravity\Ragnarok",
    "Program Files\Gravity\Ragnarok",
    "Ragnarok",
    "Games\Ragnarok",
    "Jogos\Ragnarok"
)

$Candidatos = @()
$Drives = @(Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | Where-Object { $_.Root -and [System.IO.Directory]::Exists($_.Root) })
foreach ($drv in $Drives) {
    foreach ($sub in $SubPastasComuns) {
        $cand = [System.IO.Path]::Combine($drv.Root, $sub)
        if ([System.IO.Directory]::Exists([System.IO.Path]::Combine($cand, "AI"))) {
            $Candidatos += $cand
        }
    }
}

$RoPath = ""
if ($Candidatos.Count -gt 0) {
    Write-Host "Pastas detectadas automaticamente:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $Candidatos.Count; $i++) {
        Write-Host ("  [{0}] {1}" -f ($i + 1), $Candidatos[$i])
    }
    Write-Host "  [0] Escolher outra pasta (janela ou digitar caminho)"
    $escolhaDir = Read-Host "Escolha uma opção (padrão: 1)"
    if ([string]::IsNullOrWhiteSpace($escolhaDir)) { $escolhaDir = "1" }
    if ($escolhaDir -match '^\d+$' -and [int]$escolhaDir -ge 1 -and [int]$escolhaDir -le $Candidatos.Count) {
        $RoPath = $Candidatos[[int]$escolhaDir - 1]
    }
}

if ([string]::IsNullOrWhiteSpace($RoPath)) {
    Write-Host "Digite o caminho da pasta do Ragnarok Online ou pressione ENTER para abrir a janela de seleção:" -ForegroundColor Cyan
    Write-Host "Exemplo: C:\Games\MeuServidorRO" -ForegroundColor DarkGray
    $entrada = Read-Host "Caminho (ou ENTER para procurar)"
    if ([string]::IsNullOrWhiteSpace($entrada)) {
        $RoPath = Select-FolderDialog
    } else {
        $RoPath = $entrada
    }
}

if ([string]::IsNullOrWhiteSpace($RoPath)) {
    Write-Host "[ERRO] Nenhuma pasta selecionada." -ForegroundColor Red
    exit 1
}

$RoPath = $RoPath.Trim().Trim('"').TrimEnd('\')
if (-not [System.IO.Directory]::Exists($RoPath)) {
    Write-Host "[ERRO] Caminho não encontrado: $RoPath" -ForegroundColor Red
    exit 1
}

# Normaliza caso o usuário tenha selecionado diretamente a pasta AI ou AI\USER_AI
$leafName = [System.IO.Path]::GetFileName($RoPath)
if ($leafName -ieq "USER_AI") {
    $parentAI = Split-Path -Parent $RoPath
    if ([System.IO.Path]::GetFileName($parentAI) -ieq "AI") {
        $RoPath = Split-Path -Parent $parentAI
    }
} elseif ($leafName -ieq "AI") {
    $RoPath = Split-Path -Parent $RoPath
}

$AiRoot = [System.IO.Path]::Combine($RoPath, "AI")
if (-not [System.IO.Directory]::Exists($AiRoot)) {
    [System.IO.Directory]::CreateDirectory($AiRoot) | Out-Null
}
$DestUserAI = [System.IO.Path]::Combine($AiRoot, "USER_AI")

# Backup automático se USER_AI já existir
if ([System.IO.Directory]::Exists($DestUserAI)) {
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $BackupPath = [System.IO.Path]::Combine($AiRoot, "USER_AI_backup_" + $Timestamp)
    Write-Host "[OK] Criando backup automático em: $BackupPath" -ForegroundColor Green
    Copy-Item -LiteralPath $DestUserAI -Destination $BackupPath -Recurse -Force
} else {
    [System.IO.Directory]::CreateDirectory($DestUserAI) | Out-Null
}

Write-Header "2. Escolher Preset de Homúnculo (Transclasse)"
Write-Host "  [1] Filir       (Velocidade + Pica-Pau + Voo Frenético + Dance Attack)"
Write-Host "  [2] Vanilmirth  (Capricho + Bênção Caótica + Dance Attack) [Padrão]"
Write-Host "  [3] Amistr      (Tanque + Fortaleza + Troca de Lugar + Dance Attack)"
Write-Host "  [4] Lif         (Cura Automática + Esforço Mental)"
Write-Host "  ------------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "  [5] Homúnculos S (Dieter, Sera, Eira, Bayeri, Eleanor - Futuro)" -ForegroundColor DarkGray
Write-Host "  [6] Manter meu H_Config.lua atual (apenas atualizar a IA e o Configurador)" -ForegroundColor Cyan
$presetOpt = Read-Host "Escolha o preset (1-6, padrão: 2)"
if ([string]::IsNullOrWhiteSpace($presetOpt)) { $presetOpt = "2" }

$SelectedPresetFile = $null
$KeepExistingConfig = $false

switch ($presetOpt) {
    "1" { $SelectedPresetFile = "Filir_Transclasse_Config.lua" }
    "2" { $SelectedPresetFile = "Vanilmirth_Transclasse_Config.lua" }
    "3" { $SelectedPresetFile = "Amistr_Transclasse_Config.lua" }
    "4" { $SelectedPresetFile = "Lif_Transclasse_Config.lua" }
    "5" {
        Write-Host ""
        Write-Host "  --- Homúnculos S (Expansão Futura) ---" -ForegroundColor Yellow
        Write-Host "  [1] Dieter MVP (Lava Slide + Cinzas Vulcânicas + Piroclástico)"
        Write-Host "  [2] Sera Suporte (Analgésico + Paralisia + Névoa Venenosa)"
        Write-Host "  [3] Eira Ofensivo (Eraser Cutter + Xeno Slasher + Overed Boost)"
        Write-Host "  [4] Bayeri Tank (Stein Wand + Hailege Star + Fortaleza)"
        Write-Host "  [5] Eleanor Combo (Sonic Claw + Silvervein + Midnight Frenzy)"
        $sOpt = Read-Host "  Escolha o Homúnculo S (1-5, padrão: 1)"
        if ([string]::IsNullOrWhiteSpace($sOpt)) { $sOpt = "1" }
        $HomunSMap = @{
            "1" = "Dieter_MVP_Config.lua"
            "2" = "Sera_Suporte_Config.lua"
            "3" = "Eira_Ofensivo_Config.lua"
            "4" = "Bayeri_Tank_Config.lua"
            "5" = "Eleanor_Combo_Config.lua"
        }
        if ($HomunSMap.ContainsKey($sOpt)) {
            $SelectedPresetFile = $HomunSMap[$sOpt]
        } else {
            $SelectedPresetFile = "Dieter_MVP_Config.lua"
        }
    }
    "6" { $KeepExistingConfig = $true }
    default { $SelectedPresetFile = "Vanilmirth_Transclasse_Config.lua" }
}

Write-Header "3. Política de KS (AllowKS)"
Write-Host "  [2] Liberado globalmente - ideal para Servidor Private sem regra anti-KS [Padrão]"
Write-Host "  [1] Liberado apenas na tática padrão (respeita exceções em H_Tactics.lua)"
Write-Host "  [0] Proteção anti-KS ativada (servidores oficiais / com punição de KS)"
$ksOpt = Read-Host "Escolha o modo de KS (0, 1 ou 2, padrão: 2)"
if ($ksOpt -notin @("0", "1", "2")) { $ksOpt = "2" }

Write-Header "4. Pacotes Modulares de Táticas"
Write-Host "  [1] Placas do Éden AureumRO + MVPs (Cheffênia + BioLab + Instâncias) [Recomendado]"
Write-Host "  [2] Apenas Monstros das Placas (Éden AureumRO 10+ até 91+)"
Write-Host "  [3] Apenas Cheffênia (45 MVPs Clássicos)"
Write-Host "  [4] Apenas BioLab 3, 4 e 5"
Write-Host "  [5] Apenas Instâncias"
Write-Host "  [6] Apenas Farm AFK / UP (Orcs, Formigueiro, Magma 2, Juperos)"
Write-Host "  [7] Nenhum pacote extra (usar somente H_Tactics.lua base)"
$tactOpt = Read-Host "Escolha os pacotes de táticas (1-7, padrão: 1)"
if ([string]::IsNullOrWhiteSpace($tactOpt)) { $tactOpt = "1" }

$SelectedPacks = @()
switch ($tactOpt) {
    "1" { $SelectedPacks = @("Placas_Eden_Tactics.lua", "Cheffenia_Tactics.lua", "BioLab_Tactics.lua", "Instancias_Tactics.lua") }
    "2" { $SelectedPacks = @("Placas_Eden_Tactics.lua") }
    "3" { $SelectedPacks = @("Cheffenia_Tactics.lua") }
    "4" { $SelectedPacks = @("BioLab_Tactics.lua") }
    "5" { $SelectedPacks = @("Instancias_Tactics.lua") }
    "6" { $SelectedPacks = @("Farm_AFK_Tactics.lua") }
    default { $SelectedPacks = @() }
}

Write-Header "5. Instalando Arquivos do AureumAI"

# Copia arquivos principais de USER_AI (seguro mesmo com caracteres especiais no caminho)
Get-ChildItem -LiteralPath $SourceUserAI | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination ([System.IO.Path]::Combine($DestUserAI, $_.Name)) -Recurse -Force
}
Write-Host "[OK] Arquivos principais copiados para $DestUserAI" -ForegroundColor Green

# Copia o Configurador Visual diretamente para dentro de AI\USER_AI\AureumAIConfig.html
# e injeta o caminho da instalação + servidor local de salvamento direto
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$DocsDir = [System.IO.Path]::Combine($ScriptDir, "docs")
$WebConfigSrc = [System.IO.Path]::Combine($DocsDir, "index.html")
$WebConfigDest = [System.IO.Path]::Combine($DestUserAI, "AureumAIConfig.html")
if ([System.IO.File]::Exists($WebConfigSrc)) {
    $htmlContent = [System.IO.File]::ReadAllText($WebConfigSrc, $Utf8NoBom)
    $escapedDir = ($DestUserAI | ConvertTo-Json)
    $htmlContent = $htmlContent.Replace('/*__AUREUMAI_INSTALL_DIR__*/""', $escapedDir)
    [System.IO.File]::WriteAllText($WebConfigDest, $htmlContent, $Utf8NoBom)
    Write-Host "[OK] Configurador Visual instalado em: $WebConfigDest" -ForegroundColor Green
}

$ServerSrc = [System.IO.Path]::Combine($DocsDir, "AureumAIConfigServer.ps1")
$ServerDest = [System.IO.Path]::Combine($DestUserAI, "AureumAIConfigServer.ps1")
$LauncherBat = [System.IO.Path]::Combine($DestUserAI, "Abrir_Configurador.bat")
if ([System.IO.File]::Exists($ServerSrc)) {
    Copy-Item -LiteralPath $ServerSrc -Destination $ServerDest -Force
    $CleanDestUserAI = [System.IO.Path]::GetFullPath($DestUserAI).TrimEnd('\')
    $batContent = "@echo off`r`nchcp 65001 >nul`r`ntitle AureumAI - Configurador Visual (Salvamento Direto)`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$ServerDest`" -TargetDir `"$CleanDestUserAI`"`r`nif errorlevel 1 (`r`n  echo.`r`n  echo [ERRO] O servidor local do Configurador foi encerrado inesperadamente.`r`n  pause`r`n)`r`n"
    [System.IO.File]::WriteAllText($LauncherBat, $batContent, $Utf8NoBom)
    Write-Host "[OK] Atalho de salvamento direto criado em: $LauncherBat" -ForegroundColor Green
}

# Garante pasta data\ para telemetria e amizade automática
$DataDir = [System.IO.Path]::Combine($DestUserAI, "data")
if (-not [System.IO.Directory]::Exists($DataDir)) {
    [System.IO.Directory]::CreateDirectory($DataDir) | Out-Null
}

# Aplica preset escolhido (ou restaura H_Config.lua do backup se o usuário escolheu manter)
$HConfigPath = [System.IO.Path]::Combine($DestUserAI, "H_Config.lua")
if ($KeepExistingConfig -and $BackupPath) {
    $OldHConfig = [System.IO.Path]::Combine($BackupPath, "H_Config.lua")
    if ([System.IO.File]::Exists($OldHConfig)) {
        Copy-Item -LiteralPath $OldHConfig -Destination $HConfigPath -Force
        Write-Host "[OK] Seu H_Config.lua anterior foi mantido (motor AI_main.lua e Configurador atualizados)." -ForegroundColor Green
    }
} elseif ($SelectedPresetFile) {
    $PresetSrc = [System.IO.Path]::Combine($PresetsDir, $SelectedPresetFile)
    if ([System.IO.File]::Exists($PresetSrc)) {
        Copy-Item -LiteralPath $PresetSrc -Destination $HConfigPath -Force
        Write-Host "[OK] Preset aplicado: $SelectedPresetFile" -ForegroundColor Green
    }
}

# Aplica política AllowKS em H_Config.lua e M_Config.lua
foreach ($cfgName in @("H_Config.lua", "M_Config.lua")) {
    $cfgPath = [System.IO.Path]::Combine($DestUserAI, $cfgName)
    if ([System.IO.File]::Exists($cfgPath)) {
        $content = [System.IO.File]::ReadAllText($cfgPath, $Utf8NoBom)
        if ($content -match '(?m)^AllowKS\s*=\s*-?\d+') {
            $content = [regex]::Replace($content, '(?m)^AllowKS\s*=\s*-?\d+', "AllowKS                  = $ksOpt")
        } else {
            $content = "AllowKS                  = $ksOpt`r`n" + $content
        }
        [System.IO.File]::WriteAllText($cfgPath, $content, $Utf8NoBom)
    }
}
Write-Host "[OK] Política AllowKS = $ksOpt aplicada em H_Config.lua e M_Config.lua" -ForegroundColor Green

# Instala e vincula pacotes de táticas selecionados
if ($SelectedPacks.Count -gt 0 -and [System.IO.Directory]::Exists($TaticsDir)) {
    $DestTatics = [System.IO.Path]::Combine($DestUserAI, "taticas")
    if (-not [System.IO.Directory]::Exists($DestTatics)) {
        [System.IO.Directory]::CreateDirectory($DestTatics) | Out-Null
    }
    $HTacticsPath = [System.IO.Path]::Combine($DestUserAI, "H_Tactics.lua")
    $tactContent = [System.IO.File]::ReadAllText($HTacticsPath, $Utf8NoBom)
    $dofileBlock = "`r`n-- Pacotes modulares instalados pelo AureumAI`r`n"
    foreach ($pack in $SelectedPacks) {
        $packSrc = [System.IO.Path]::Combine($TaticsDir, $pack)
        if ([System.IO.File]::Exists($packSrc)) {
            Copy-Item -LiteralPath $packSrc -Destination ([System.IO.Path]::Combine($DestTatics, $pack)) -Force
            $dofileBlock += "dofile(`"./AI/USER_AI/taticas/$pack`")`r`n"
            Write-Host "[OK] Pacote de táticas instalado: $pack" -ForegroundColor Green
        }
    }
    $tactContent = $tactContent.TrimEnd() + "`r`n" + $dofileBlock
    [System.IO.File]::WriteAllText($HTacticsPath, $tactContent, $Utf8NoBom)
}

# Verifica arquivos base do AzzyAI 1.56
Write-Header "6. Verificação da Base AzzyAI 1.56"
$BaseFiles = @("AI.lua", "Const_.lua", "AzzyUtil.lua", "Defaults.lua", "H_SkillList.lua")
$Missing = @()
foreach ($f in $BaseFiles) {
    if (-not [System.IO.File]::Exists([System.IO.Path]::Combine($DestUserAI, $f))) {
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
Write-Host "Dica: abra Abrir_Configurador.bat dentro de AI\USER_AI para personalizar e salvar direto na pasta!" -ForegroundColor Green

if ([System.IO.File]::Exists($LauncherBat)) {
    Write-Host ""
    $openNow = Read-Host "Deseja abrir o Configurador Visual agora (já salvando direto em AI\USER_AI)? [S/N, padrão: S]"
    if ([string]::IsNullOrWhiteSpace($openNow) -or $openNow -match '^[sSyY]') {
        Start-Process -FilePath $LauncherBat -WorkingDirectory $DestUserAI
    }
}
