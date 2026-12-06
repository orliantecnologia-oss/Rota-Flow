<#
.SYNOPSIS
    Script de build oficial de producao do RotaFlow Android (Flutter).
.DESCRIPTION
    Executa verificacao estatica, testes automatizados e gera os pacotes
    APK por ABI (--split-per-abi) e AAB assinados, copiando-os para APKS_COMPILADOS\.
#>

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$AppDir = Join-Path $RootDir "01_APLICATIVO_CLIENTE"
$OutDir = Join-Path $RootDir "APKS_COMPILADOS"

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

Push-Location $AppDir
try {
    Write-Host "[1/5] Baixando dependencias..." -ForegroundColor Cyan
    flutter pub get

    Write-Host "[2/5] Executando flutter analyze..." -ForegroundColor Cyan
    flutter analyze
    if ($LASTEXITCODE -ne 0) { throw "Falha na analise estatica." }

    Write-Host "[3/5] Executando testes unitarios e de UI..." -ForegroundColor Cyan
    flutter test
    if ($LASTEXITCODE -ne 0) { throw "Falha nos testes." }

    Write-Host "[4/5] Compilando APKs Release por ABI (ofuscados + R8)..." -ForegroundColor Cyan
    flutter build apk --release --split-per-abi `
        --flavor production `
        --dart-define-from-file=.env.production.json `
        --obfuscate `
        --split-debug-info=debug-symbols/apk
    if ($LASTEXITCODE -ne 0) { throw "Falha ao gerar APKs." }

    Write-Host "[5/5] Compilando Android App Bundle (.aab) para Google Play..." -ForegroundColor Cyan
    flutter build appbundle --release `
        --flavor production `
        --dart-define-from-file=.env.production.json `
        --obfuscate `
        --split-debug-info=debug-symbols/aab
    if ($LASTEXITCODE -ne 0) { throw "Falha ao gerar AAB." }

    $ApkOut = Join-Path $AppDir "build\app\outputs\flutter-apk"
    Get-ChildItem -Path $ApkOut -Filter "*production-release.apk" | ForEach-Object {
        Copy-Item $_.FullName -Destination (Join-Path $OutDir $_.Name) -Force
    }

    $AabFile = Join-Path $AppDir "build\app\outputs\bundle\productionRelease\app-production-release.aab"
    if (Test-Path $AabFile) {
        Copy-Item $AabFile -Destination (Join-Path $OutDir "rotaflow-production-release.aab") -Force
    }

    Write-Host ""
    Write-Host "Build concluido com sucesso! Artefatos em ${OutDir}:" -ForegroundColor Green
    Get-ChildItem $OutDir | Select-Object Name, @{Name="MB";Expression={[math]::Round($_.Length / 1MB, 2)}} | Format-Table -AutoSize
}
finally {
    Pop-Location
}
