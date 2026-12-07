# Exercice 2 - Chargement du module MonModule dans la session PowerShell
# et vérification de son chargement avec Get-Command.

$cheminModule = Join-Path $PSScriptRoot "MonModule.psm1"

# -Force : recharge le module s'il a déjà été importé (après modification)
Import-Module -Name $cheminModule -Force

# Vérification : le module apparaît parmi les modules chargés
Get-Module -Name MonModule | Format-Table -AutoSize

# Vérification avec Get-Command : liste des commandes exposées par le module
Get-Command -Module MonModule | Format-Table -AutoSize
