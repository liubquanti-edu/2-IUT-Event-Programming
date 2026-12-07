# Exercice 3 - Utilisation des fonctions définies dans le module MonModule.

Import-Module -Name (Join-Path $PSScriptRoot "MonModule.psm1") -Force

# Message de bienvenue (paramètre nommé puis positionnel)
Get-Salutation -Nom "Alice"
Get-Salutation $env:USERNAME

# Date et heure actuelles
Get-DateInfo

# Aide intégrée aux fonctions du module
Get-Help Get-Salutation
