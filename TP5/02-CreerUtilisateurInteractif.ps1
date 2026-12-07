# Exercice 2.1 - Script de création d'un utilisateur AD : les informations
# de l'utilisateur à créer sont demandées à l'opérateur.

Import-Module ActiveDirectory

$prenom = Read-Host "Prénom"
$nom    = Read-Host "Nom"
$login  = Read-Host "Login (SamAccountName)"
$mail   = Read-Host "Adresse mail"
$motDePasse = Read-Host "Mot de passe" -AsSecureString

# On refuse de créer un utilisateur dont le login existe déjà
if (Get-ADUser -Filter "SamAccountName -eq '$login'") {
    Write-Warning "L'utilisateur '$login' existe déjà."
    return
}

try {
    New-ADUser -Name "$prenom $nom" `
               -GivenName $prenom `
               -Surname $nom `
               -SamAccountName $login `
               -UserPrincipalName "$login@$((Get-ADDomain).DNSRoot)" `
               -EmailAddress $mail `
               -AccountPassword $motDePasse `
               -Enabled $true `
               -ErrorAction Stop

    Write-Host "Utilisateur '$login' créé." -ForegroundColor Green
    Get-ADUser -Identity $login -Properties EmailAddress |
        Select-Object Name, SamAccountName, EmailAddress, Enabled
}
catch {
    Write-Error "Échec de la création de '$login' : $($_.Exception.Message)"
}
