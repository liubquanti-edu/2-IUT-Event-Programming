# Exercice 1.3 - Vérifier si un port spécifique est ouvert
# (cmdlet Test-NetConnection). Par défaut : port 80 (HTTP).
#
# Exemples :
#   .\03-TestPort.ps1
#   .\03-TestPort.ps1 -Hote www.google.com -Port 443
#   .\03-TestPort.ps1 -Hote localhost -Port 3389

param(
    [string]$Hote = "localhost",
    [ValidateRange(1, 65535)]
    [int]$Port = 80
)

Write-Host "Test du port $Port sur $Hote ..." -ForegroundColor Cyan

# -WarningAction SilentlyContinue : évite l'avertissement "TCP connect failed"
$resultat = Test-NetConnection -ComputerName $Hote -Port $Port -WarningAction SilentlyContinue

if ($resultat.TcpTestSucceeded) {
    Write-Host "Le port $Port est OUVERT sur $Hote ($($resultat.RemoteAddress))" -ForegroundColor Green
} else {
    Write-Host "Le port $Port est FERMÉ ou filtré sur $Hote" -ForegroundColor Red
}

# Côté machine locale : un processus écoute-t-il sur ce port ?
$ecoute = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($ecoute) {
    $proc = (Get-Process -Id $ecoute[0].OwningProcess -ErrorAction SilentlyContinue).ProcessName
    Write-Host "En local, le port $Port est en écoute (processus : $proc)."
} else {
    Write-Host "En local, aucun processus n'écoute sur le port $Port."
}

$resultat | Select-Object ComputerName, RemoteAddress, RemotePort, InterfaceAlias, TcpTestSucceeded
