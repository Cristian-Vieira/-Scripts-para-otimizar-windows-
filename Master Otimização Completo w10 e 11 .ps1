# ============================================
# OTIMIZADOR WINDOWS 10/11 (VERSÃO CORRIGIDA)
# Necessario copiar o script completo e colar no terminal do powershell com privilégios de administrador
# ============================================

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host " INICIANDO OTIMIZACAO DO WINDOWS "
Write-Host "=====================================" -ForegroundColor Cyan

# Função auxiliar para garantir que a chave de registro exista e definir o valor
function Set-RegistryKey {
    param (
        [string]$Path,
        [string]$Name,
        [string]$Value,
        [string]$PropertyType = "DWord"
    )
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $PropertyType -Force | Out-Null
}

# ============================================
# 1. DESATIVAR SERVICOS
# ============================================

$services = @(
    "DiagTrack",
    "dmwappushservice",
    "dmwappushsvc",
    "WMPNetworkSvc",
    "XblAuthManager",
    "XblGameSave",
    "XboxNetApiSvc",
    "Fax",
    "MapsBroker",
    "WerSvc",
    "TrkWks",
    "RemoteRegistry",
    "RetailDemo",
    "SharedAccess",
    "wisvc",
    "HomeGroupListener",
    "HomeGroupProvider",
    "RemoteAccess",
    "SessionEnv"
)

Write-Host "`n[1/10] Desativando servicos..." -ForegroundColor Yellow

foreach ($service in $services) {

    $svc = Get-Service -Name $service -ErrorAction SilentlyContinue

    if ($svc) {

        try {
            Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
            Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue

            Write-Host "Servico desativado: $service" -ForegroundColor Green
        }
        catch {
            Write-Host "Falha ao alterar: $service" -ForegroundColor DarkYellow
        }
    }
}

# ============================================
# 2. TELEMETRIA
# ============================================

Write-Host "`n[2/10] Desativando telemetria..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0

# ============================================
# 3. CORTANA / BUSCA / COPILOT
# ============================================

Write-Host "`n[3/10] Desativando Cortana e Copilot..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0
Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "DisableWebSearch" -Value 1

Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -Value 1
Set-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\Shell\Copilot" -Name "TurnOffCopilot" -Value 1

# ============================================
# 4. GAME DVR
# ============================================

Write-Host "`n[4/10] Desativando Game DVR..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -Value 0
Set-RegistryKey -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0

# ============================================
# 5. CLOUD / ANUNCIOS
# ============================================

Write-Host "`n[5/10] Desativando anuncios e sugestoes..." -ForegroundColor Yellow

$cloud = @(
    "DisableWindowsConsumerFeatures",
    "DisableSoftLanding",
    "DisableThirdPartySuggestions",
    "DisableWindowsSpotlightFeatures"
)

foreach ($item in $cloud) {
    Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name $item -Value 1
}

# ============================================
# 6. PERFORMANCE
# ============================================

Write-Host "`n[6/10] Aplicando ajustes de performance..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "ClearPageFileAtShutdown" -Value 0

Set-RegistryKey -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -Value 4294967295

Set-RegistryKey -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 0

# Desativa hibernacao
powercfg -h off

# ============================================
# 7. PRIVACIDADE
# ============================================

Write-Host "`n[7/10] Aplicando configuracoes de privacidade..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Biometrics" -Name "Enabled" -Value 0

# ============================================
# 8. INTERFACE VISUAL
# ============================================

Write-Host "`n[8/10] Ajustando interface visual..." -ForegroundColor Yellow

Set-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0

Set-RegistryKey -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value "9012038010000000" -PropertyType "Binary"

Set-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0

Set-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0

# ============================================
# 9. REMOVER APPS
# ============================================

Write-Host "`n[9/10] Removendo aplicativos desnecessarios..." -ForegroundColor Yellow

$apps = @(
    "xbox",
    "skype",
    "solitaire",
    "zune",
    "getstarted",
    "YourPhone",
    "PowerAutomateDesktop",
    "Teams",
    "bing",
    "MicrosoftOfficeHub"
)

foreach ($app in $apps) {

    Get-AppxPackage *$app* -ErrorAction SilentlyContinue |
    Remove-AppxPackage -ErrorAction SilentlyContinue
}

Get-AppxProvisionedPackage -Online | Where-Object {

    $_.DisplayName -match "xbox|skype|Teams|solitaire|zune|getstarted|YourPhone|PowerAutomateDesktop|bing|MicrosoftOfficeHub"

} | ForEach-Object {

    Remove-AppxProvisionedPackage -Online `
    -PackageName $_.PackageName `
    -ErrorAction SilentlyContinue
}

# ============================================
# 10. TAREFAS AGENDADAS
# ============================================

Write-Host "`n[10/10] Desativando tarefas agendadas..." -ForegroundColor Yellow

$taskPaths = @(
    "\Microsoft\Windows\Application Experience\",
    "\Microsoft\Windows\Customer Experience Improvement Program\",
    "\Microsoft\Windows\Autochk\",
    "\Microsoft\Windows\DiskDiagnostic\",
    "\Microsoft\Windows\Feedback\"
)

foreach ($path in $taskPaths) {

    Get-ScheduledTask -TaskPath $path -ErrorAction SilentlyContinue |
    Disable-ScheduledTask -ErrorAction SilentlyContinue
}

# ============================================
# LIMPEZA
# ============================================

Write-Host "`nLimpando arquivos temporarios..." -ForegroundColor Yellow

Remove-Item "$env:TEMP\*" `
-Recurse `
-Force `
-ErrorAction SilentlyContinue

Remove-Item "C:\Windows\Temp\*" `
-Recurse `
-Force `
-ErrorAction SilentlyContinue

# ============================================
# FINAL
# ============================================

Write-Host ""
Write-Host "=====================================" -ForegroundColor Green
Write-Host " OTIMIZACAO CONCLUIDA "
Write-Host "=====================================" -ForegroundColor Green

Write-Host "`nReinicie o computador para aplicar todas as alteracoes." -ForegroundColor Cyan

pause
# Ultimate Performance
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61

