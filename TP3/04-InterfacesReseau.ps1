# Exercice 2 - Configuration des interfaces réseau
#   1. Lister toutes les interfaces réseau de la machine
#   2. Vérifier l'adresse IP de chaque interface
#   3. Configurer une adresse IP statique sur une interface (droits admin requis)
#   4. Enregistrer ces informations dans un fichier de rapport
#
# Sans paramètre, le script ne fait que lister et générer le rapport.
# Pour configurer une IP statique (console lancée en administrateur) :
#   .\04-InterfacesReseau.ps1 -Interface "Ethernet" -AdresseIP 192.168.1.50 `
#       -LongueurPrefixe 24 -Passerelle 192.168.1.1 -DNS 8.8.8.8, 1.1.1.1
# -WhatIf permet de simuler la configuration sans rien modifier.

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$Interface,
    [string]$AdresseIP,
    [ValidateRange(1, 32)]
    [int]$LongueurPrefixe = 24,
    [string]$Passerelle,
    [string[]]$DNS,
    [string]$Rapport = "$env:TEMP\TP3-RapportInterfaces.txt"
)

$lignes = New-Object System.Collections.Generic.List[string]
$lignes.Add("Rapport des interfaces réseau - $env:COMPUTERNAME - $(Get-Date)")
$lignes.Add("=" * 70)

# --- 1. Liste de toutes les interfaces ----------------------------------
$adaptateurs = Get-NetAdapter | Sort-Object ifIndex
Write-Host "=== Interfaces réseau ===" -ForegroundColor Cyan
$tableau = $adaptateurs | Format-Table ifIndex, Name, InterfaceDescription, Status, MacAddress, LinkSpeed -AutoSize | Out-String
Write-Host $tableau
$lignes.Add("`r`n[Interfaces réseau]")
$lignes.Add($tableau.TrimEnd())

# --- 2. Adresse IP de chaque interface ----------------------------------
Write-Host "=== Adresses IP par interface ===" -ForegroundColor Cyan
$lignes.Add("`r`n[Adresses IP]")
foreach ($a in $adaptateurs) {
    $ips = Get-NetIPAddress -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue
    $config = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue
    $dhcp = (Get-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).Dhcp

    $lignes.Add("$($a.Name) (index $($a.ifIndex), $($a.Status))")
    if (-not $ips) {
        $lignes.Add("    Aucune adresse IP")
    }
    foreach ($ip in $ips) {
        $lignes.Add("    $($ip.AddressFamily) : $($ip.IPAddress)/$($ip.PrefixLength) ($($ip.PrefixOrigin))")
    }
    if ($config.IPv4DefaultGateway) {
        $lignes.Add("    Passerelle : $($config.IPv4DefaultGateway.NextHop -join ', ')")
    }
    if ($config.DNSServer.ServerAddresses) {
        $lignes.Add("    DNS        : $(($config.DNSServer | Where-Object AddressFamily -eq 2).ServerAddresses -join ', ')")
    }
    if ($dhcp) { $lignes.Add("    DHCP IPv4  : $dhcp") }
}
$lignes | Select-Object -Skip ($lignes.IndexOf("`r`n[Adresses IP]") + 1) | ForEach-Object { Write-Host $_ }

# --- 3. Configuration d'une IP statique ---------------------------------
$lignes.Add("`r`n[Configuration IP statique]")
$estAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).
    IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $Interface -or -not $AdresseIP) {
    $msg = "Aucune configuration demandée (paramètres -Interface et -AdresseIP absents)."
    Write-Host "`n$msg" -ForegroundColor Yellow
    $lignes.Add($msg)
}
elseif (-not $estAdmin) {
    $msg = "Droits administrateur absents : configuration de $AdresseIP sur '$Interface' ignorée."
    Write-Warning $msg
    $lignes.Add($msg)
}
elseif (-not (Get-NetAdapter -Name $Interface -ErrorAction SilentlyContinue)) {
    $msg = "Interface '$Interface' introuvable."
    Write-Warning $msg
    $lignes.Add($msg)
}
elseif ($PSCmdlet.ShouldProcess($Interface, "Configurer l'adresse IP statique $AdresseIP/$LongueurPrefixe")) {
    try {
        # Désactive le DHCP puis supprime les anciennes adresses/routes IPv4
        Set-NetIPInterface -InterfaceAlias $Interface -AddressFamily IPv4 -Dhcp Disabled -ErrorAction Stop
        Get-NetIPAddress -InterfaceAlias $Interface -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
        Get-NetRoute -InterfaceAlias $Interface -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue |
            Remove-NetRoute -Confirm:$false -ErrorAction SilentlyContinue

        $params = @{
            InterfaceAlias = $Interface
            IPAddress      = $AdresseIP
            PrefixLength   = $LongueurPrefixe
            AddressFamily  = "IPv4"
            ErrorAction    = "Stop"
        }
        if ($Passerelle) { $params.DefaultGateway = $Passerelle }
        New-NetIPAddress @params | Out-Null

        if ($DNS) {
            Set-DnsClientServerAddress -InterfaceAlias $Interface -ServerAddresses $DNS -ErrorAction Stop
        }

        $msg = "IP statique $AdresseIP/$LongueurPrefixe configurée sur '$Interface'" +
            $(if ($Passerelle) { ", passerelle $Passerelle" }) +
            $(if ($DNS) { ", DNS $($DNS -join ', ')" })
        Write-Host $msg -ForegroundColor Green
        $lignes.Add($msg)
        $lignes.Add((Get-NetIPConfiguration -InterfaceAlias $Interface | Out-String).TrimEnd())
    }
    catch {
        $msg = "Échec de la configuration : $($_.Exception.Message)"
        Write-Error $msg
        $lignes.Add($msg)
    }
}

# --- 4. Rapport ---------------------------------------------------------
$lignes | Out-File -FilePath $Rapport -Encoding utf8
Write-Host "`nRapport enregistré dans : $Rapport" -ForegroundColor Cyan

# Pour revenir en DHCP (administrateur) :
#   Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled
#   Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
