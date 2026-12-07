# Exercice 3.2 - Script d'insertion d'utilisateurs dans un groupe AD.
# On demande le nombre d'utilisateurs à ajouter, puis le nom de chaque
# utilisateur, qui est inséré dans le groupe.

Import-Module ActiveDirectory

# Groupe cible : on redemande tant qu'il n'existe pas
do {
    $groupe = Read-Host "Nom du groupe"
    $existe = [bool](Get-ADGroup -Filter "Name -eq '$groupe'")
    if (-not $existe) { Write-Warning "Le groupe '$groupe' n'existe pas." }
} until ($existe)

# Nombre d'utilisateurs : entier strictement positif
do {
    $saisie = Read-Host "Nombre d'utilisateurs à ajouter"
    $nombre = 0
    $valide = [int]::TryParse($saisie, [ref]$nombre) -and $nombre -gt 0
} until ($valide)

for ($i = 1; $i -le $nombre; $i++) {
    $login = Read-Host "Login de l'utilisateur $i/$nombre"

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$login'")) {
        Write-Warning "L'utilisateur '$login' n'existe pas, recommencez."
        $i--   # on redemande le même rang
        continue
    }

    try {
        Add-ADGroupMember -Identity $groupe -Members $login -ErrorAction Stop
        Write-Host "'$login' ajouté au groupe '$groupe'." -ForegroundColor Green
    }
    catch {
        Write-Error "Échec de l'ajout de '$login' : $($_.Exception.Message)"
    }
}

# Vérification : membres actuels du groupe
Get-ADGroupMember -Identity $groupe | Select-Object Name, SamAccountName
