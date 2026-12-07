# Exercice 1.1 - Vérifier les connexions réseau actives sur la machine locale
# (cmdlet Get-NetTCPConnection, module NetTCPIP).

# Connexions TCP établies, avec le nom du processus propriétaire
$connexions = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue |
    Select-Object LocalAddress, LocalPort, RemoteAddress, RemotePort, State,
        @{ Name = "Processus"; Expression = {
            (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName } }

Write-Host "=== Connexions TCP établies : $(@($connexions).Count) ===" -ForegroundColor Cyan
$connexions | Sort-Object RemoteAddress | Format-Table -AutoSize

# Ports en écoute (services qui attendent des connexions entrantes)
$ecoute = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
    Select-Object LocalAddress, LocalPort,
        @{ Name = "Processus"; Expression = {
            (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName } }

Write-Host "=== Ports TCP en écoute : $(@($ecoute).Count) ===" -ForegroundColor Cyan
$ecoute | Sort-Object LocalPort | Format-Table -AutoSize

# Résumé : nombre de connexions par état
Write-Host "=== Répartition par état ===" -ForegroundColor Cyan
Get-NetTCPConnection | Group-Object State | Sort-Object Count -Descending |
    Format-Table Name, Count -AutoSize
