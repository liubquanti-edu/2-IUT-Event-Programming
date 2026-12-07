# Exercice 2.2 - Script de création d'utilisateurs AD à partir d'un fichier CSV.
#
# Format attendu du fichier (séparateur ';') :
#   Prenom;Nom;Login;Mail;MotDePasse
# Exemple : voir utilisateurs.csv dans le même dossier.
#
# Utilisation : .\03-CreerUtilisateursCsv.ps1 [-Chemin .\utilisateurs.csv]

param(
    [string]$Chemin = (Join-Path $PSScriptRoot "utilisateurs.csv")
)

Import-Module ActiveDirectory

$domaine = (Get-ADDomain).DNSRoot
$utilisateurs = Import-Csv -Path $Chemin -Delimiter ';' -Encoding UTF8

foreach ($u in $utilisateurs) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($u.Login)'") {
        Write-Warning "L'utilisateur '$($u.Login)' existe déjà, ignoré."
        continue
    }

    try {
        New-ADUser -Name "$($u.Prenom) $($u.Nom)" `
                   -GivenName $u.Prenom `
                   -Surname $u.Nom `
                   -SamAccountName $u.Login `
                   -UserPrincipalName "$($u.Login)@$domaine" `
                   -EmailAddress $u.Mail `
                   -AccountPassword (ConvertTo-SecureString $u.MotDePasse -AsPlainText -Force) `
                   -Enabled $true `
                   -ErrorAction Stop

        Write-Host "Utilisateur '$($u.Login)' créé." -ForegroundColor Green
    }
    catch {
        Write-Error "Échec de la création de '$($u.Login)' : $($_.Exception.Message)"
    }
}
