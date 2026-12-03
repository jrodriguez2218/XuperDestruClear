<#
  Publica una nueva version OTA de XuperDestruClear en este repo.

  Uso (desde la carpeta del repo):
    .\publicar.ps1 -Apk "C:\ruta\XuperDestruClear.apk" -VersionCode 43824 -VersionName "4.35.42" -Notas "Que cambio"

  Requisitos:
    - La APK debe estar firmada con LA MISMA clave que la version instalada.
    - VersionCode debe ser MAYOR que el instalado y coincidir con el de la APK.
#>
param(
  [Parameter(Mandatory)] [string]$Apk,
  [Parameter(Mandatory)] [int]$VersionCode,
  [Parameter(Mandatory)] [string]$VersionName,
  [string]$Notas = "Mejoras de XuperDestruClear.",
  [int]$MinSdk = 24,
  [switch]$NoPush
)
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$usuario = 'jrodriguez2218'
$nombreRepo = 'XuperDestruClear'

if (-not (Test-Path $Apk)) { throw "No existe la APK: $Apk" }

$destDir = Join-Path $repo "releases\apkv5\$VersionCode"
New-Item -ItemType Directory -Force $destDir | Out-Null
$dest = Join-Path $destDir 'XuperDestruClear.apk'
Copy-Item $Apk $dest -Force

$size = (Get-Item $dest).Length
$sha = (Get-FileHash $dest -Algorithm SHA256).Hash.ToLower()

$manifest = [ordered]@{
  packageName = 'com.xuper.destruclear'
  versionCode = $VersionCode
  versionName = $VersionName
  minSdk      = $MinSdk
  url         = "https://raw.githubusercontent.com/$usuario/$nombreRepo/main/releases/apkv5/$VersionCode/XuperDestruClear.apk"
  size        = $size
  sha256      = $sha
  notes       = $Notas
}
$json = $manifest | ConvertTo-Json
$otaDir = Join-Path $repo 'ota'
New-Item -ItemType Directory -Force $otaDir | Out-Null
# UTF-8 sin BOM (la app espera JSON limpio)
[System.IO.File]::WriteAllText((Join-Path $otaDir 'apkv5.json'), $json, (New-Object System.Text.UTF8Encoding $false))

Write-Host "Manifiesto actualizado:" -ForegroundColor Green
Write-Host $json

if (-not $NoPush) {
  git -C $repo add -A
  git -C $repo commit -m "OTA $VersionName ($VersionCode)"
  git -C $repo push origin main
  Write-Host "Publicado. Las apps lo veran en el proximo arranque." -ForegroundColor Green
}
