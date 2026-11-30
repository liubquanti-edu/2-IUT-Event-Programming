# Exercice 3 - Balayage ping d'une plage d'adresses IP
#   1. Saisie d'une adresse IP de base (ex. 192.168.1.0)
#   2. Saisie de la plage d'adresses (ex. de 1 à 254)
#   3. Ping de chaque adresse dans une boucle
#   4. Affichage du résultat (réussi / échoué) dans la console
#   5. Enregistrement des résultats dans un fichier texte
#
# On utilise la classe .NET Ping pour pouvoir fixer un délai d'attente court
# (Test-Connection de PowerShell 5.1 attend ~4 s par adresse injoignable).

$fichier = "$env:TEMP\TP3-ResultatsPing.txt"
$delaiMs = 500

# --- Saisie et validation de l'adresse de base ---------------------------
do {
    $base = Read-Host "Adresse IP de base (ex. 192.168.1.0)"
    $ip = $null
    $valide = [System.Net.IPAddress]::TryParse($base, [ref]$ip) -and
              $ip.AddressFamily -eq 'InterNetwork' -and
              $base -match '^\d{1,3}(\.\d{1,3}){3}$'
    if (-not $valide) { Write-Host "Adresse IPv4 invalide." -ForegroundColor Red }
} until ($valide)

# On garde les trois premiers octets : 192.168.1.0 -> 192.168.1
$prefixe = ($base -split '\.')[0..2] -join '.'

# --- Saisie et validation de la plage ------------------------------------
function Read-Octet([string]$message, [int]$defaut) {
    while ($true) {
        $saisie = Read-Host "$message [$defaut]"
        if ([string]::IsNullOrWhiteSpace($saisie)) { return $defaut }
        $n = 0
        if ([int]::TryParse($saisie, [ref]$n) -and $n -ge 1 -and $n -le 254) { return $n }
        Write-Host "Entrez un nombre entre 1 et 254." -ForegroundColor Red
    }
}

do {
    $debut = Read-Octet "Début de la plage" 1
    $fin   = Read-Octet "Fin de la plage" 254
    if ($debut -gt $fin) { Write-Host "Le début doit être inférieur ou égal à la fin." -ForegroundColor Red }
} until ($debut -le $fin)

# --- Boucle de ping ------------------------------------------------------
$entete = "Balayage ping de $prefixe.$debut à $prefixe.$fin - $(Get-Date)"
Write-Host "`n$entete" -ForegroundColor Cyan
$resultats = New-Object System.Collections.Generic.List[string]
$resultats.Add($entete)
$resultats.Add("-" * $entete.Length)

$ping = New-Object System.Net.NetworkInformation.Ping
$nbReussis = 0
$total = $fin - $debut + 1

for ($i = $debut; $i -le $fin; $i++) {
    $adresse = "$prefixe.$i"
    Write-Progress -Activity "Balayage ping" -Status $adresse -PercentComplete ((($i - $debut + 1) / $total) * 100)

    try {
        $reponse = $ping.Send($adresse, $delaiMs)
        $ok = $reponse.Status -eq 'Success'
    } catch {
        $ok = $false
    }

    if ($ok) {
        $nbReussis++
        $ligne = "{0,-16} : RÉUSSI ({1} ms)" -f $adresse, $reponse.RoundtripTime
        Write-Host $ligne -ForegroundColor Green
    } else {
        $ligne = "{0,-16} : ÉCHOUÉ" -f $adresse
        Write-Host $ligne -ForegroundColor Red
    }
    $resultats.Add($ligne)
}
Write-Progress -Activity "Balayage ping" -Completed
$ping.Dispose()

# --- Résumé et enregistrement -------------------------------------------
$resume = "Total : $total adresse(s), $nbReussis réussie(s), $($total - $nbReussis) échouée(s)"
Write-Host "`n$resume" -ForegroundColor Cyan
$resultats.Add("")
$resultats.Add($resume)

$resultats | Out-File -FilePath $fichier -Encoding utf8
Write-Host "Résultats enregistrés dans : $fichier" -ForegroundColor Cyan
