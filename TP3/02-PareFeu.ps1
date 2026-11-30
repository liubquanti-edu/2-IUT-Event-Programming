# Exercice 1.2 - Vérifier si le pare-feu est activé sur la machine
# (cmdlet Get-NetFirewallProfile, module NetSecurity).
# Windows possède trois profils : Domain, Private et Public.

$profils = Get-NetFirewallProfile

$profils | Format-Table Name, Enabled, DefaultInboundAction, DefaultOutboundAction -AutoSize

foreach ($p in $profils) {
    if ($p.Enabled) {
        Write-Host "Profil $($p.Name) : pare-feu ACTIVÉ" -ForegroundColor Green
    } else {
        Write-Host "Profil $($p.Name) : pare-feu DÉSACTIVÉ" -ForegroundColor Red
    }
}

# Profil(s) réellement utilisé(s) par les connexions actuelles
$actifs = (Get-NetConnectionProfile).NetworkCategory | Sort-Object -Unique
Write-Host "`nProfil(s) réseau en cours d'utilisation : $($actifs -join ', ')"

# Conclusion globale
$desactives = $profils | Where-Object { -not $_.Enabled }
if ($desactives) {
    Write-Warning "Le pare-feu est désactivé pour : $($desactives.Name -join ', ')"
    # Pour le réactiver (droits administrateur requis) :
    #   Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True
} else {
    Write-Host "Le pare-feu est activé sur tous les profils." -ForegroundColor Green
}
