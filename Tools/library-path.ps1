<#
.SYNOPSIS
  Ajoute les dossiers Source\* au chemin de bibliotheque de RAD Studio (Win32 et Win64), ou les retire.

.DESCRIPTION
  Appele par install-packages.bat, RAD Studio ferme. Les autres dossiers du chemin, leur
  ordre et leurs macros $(...) sont conserves ; un dossier deja present n'est pas ajoute
  deux fois.

.EXAMPLE
  .\Tools\library-path.ps1 add HKCU\Software\Embarcadero\BDS\37.0
#>
param(
  [Parameter(Mandatory)] [ValidateSet('add', 'remove')] [string]$Action,
  [Parameter(Mandatory)] [string]$Key
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Dirs = 'Core', 'Designer', 'Xaml', 'Extensible' | ForEach-Object { Join-Path $Root "Source\$_" }

foreach ($Platform in 'Win32', 'Win64') {
  $Path = "Registry::$Key\Library\$Platform"
  if (-not (Test-Path -LiteralPath $Path)) {
    if ($Action -eq 'remove') { continue }
    # cle absente : RAD Studio n'a jamais demarre, ne pas ecrire un chemin sans ses valeurs par defaut
    Write-Host "Chemin de bibliotheque $Platform introuvable : demarrer RAD Studio une fois, puis relancer."
    exit 1
  }
  $Item = Get-Item -LiteralPath $Path
  $Old = [string]$Item.GetValue('Search Path', '', 'DoNotExpandEnvironmentNames')
  $Kept = @($Old -split ';' | Where-Object { $_ -and ($Dirs -notcontains $_.TrimEnd('\')) })
  if ($Action -eq 'add') { $Kept += $Dirs }
  $New = $Kept -join ';'
  if ($New -ne $Old) { Set-ItemProperty -LiteralPath $Path -Name 'Search Path' -Value $New }
}
