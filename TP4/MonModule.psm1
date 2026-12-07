# Module MonModule - TP3
# Contient deux fonctions : Get-Salutation et Get-DateInfo.

function Get-Salutation {
    <#
    .SYNOPSIS
        Affiche un message de bienvenue pour l'utilisateur.
    .PARAMETER Nom
        Nom de l'utilisateur à saluer.
    .EXAMPLE
        Get-Salutation -Nom "Alice"
    #>
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Nom
    )

    "Bonjour, $Nom ! Bienvenue dans PowerShell."
}

function Get-DateInfo {
    <#
    .SYNOPSIS
        Affiche la date et l'heure actuelles.
    .EXAMPLE
        Get-DateInfo
    #>
    $maintenant = Get-Date
    "Nous sommes le $($maintenant.ToString('dd\/MM\/yyyy')) et il est $($maintenant.ToString('HH:mm:ss'))."
}

# Seules ces deux fonctions sont exposées à la session qui importe le module
Export-ModuleMember -Function Get-Salutation, Get-DateInfo
