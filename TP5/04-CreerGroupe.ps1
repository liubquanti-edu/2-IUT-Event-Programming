# Exercice 3.1 - Script de création d'un groupe AD : les informations
# du groupe à créer sont demandées à l'opérateur.

Import-Module ActiveDirectory

$nom         = Read-Host "Nom du groupe"
$description = Read-Host "Description"

# Étendue du groupe : on redemande tant que la saisie n'est pas valide
do {
    $etendue = Read-Host "Étendue (DomainLocal / Global / Universal)"
} until ($etendue -in "DomainLocal", "Global", "Universal")

# Catégorie du groupe
do {
    $categorie = Read-Host "Catégorie (Security / Distribution)"
} until ($categorie -in "Security", "Distribution")

if (Get-ADGroup -Filter "Name -eq '$nom'") {
    Write-Warning "Le groupe '$nom' existe déjà."
    return
}

try {
    New-ADGroup -Name $nom `
                -SamAccountName $nom `
                -Description $description `
                -GroupScope $etendue `
                -GroupCategory $categorie `
                -ErrorAction Stop

    Write-Host "Groupe '$nom' créé." -ForegroundColor Green
    Get-ADGroup -Identity $nom -Properties Description |
        Select-Object Name, GroupScope, GroupCategory, Description
}
catch {
    Write-Error "Échec de la création du groupe '$nom' : $($_.Exception.Message)"
}
