# Exercice 1 - Création de l'utilisateur AlbertMatin, vérification qu'il est
# inactif, puis activation avec Enable-ADAccount.
#
# Remarque : à exécuter sur un contrôleur de domaine (ou un poste avec RSAT),
# dans une console lancée en tant qu'administrateur du domaine.

Import-Module ActiveDirectory

$login = "AlbertMatin"
$motDePasse = ConvertTo-SecureString "Pwd2019" -AsPlainText -Force

# Création de l'utilisateur.
# Sans -Enabled $true, New-ADUser crée un compte désactivé.
New-ADUser -Name "Albert Matin" `
           -GivenName "Albert" `
           -Surname "Matin" `
           -SamAccountName $login `
           -UserPrincipalName "$login@$((Get-ADDomain).DNSRoot)" `
           -EmailAddress "martin@uca.fr" `
           -AccountPassword $motDePasse `
           -PasswordNeverExpires $true `
           -CannotChangePassword $true

# Vérification : le compte vient d'être créé, il est inactif (Enabled = False)
Get-ADUser -Identity $login -Properties EmailAddress, PasswordNeverExpires, CannotChangePassword |
    Select-Object SamAccountName, EmailAddress, Enabled, PasswordNeverExpires, CannotChangePassword

# Activation du compte
Enable-ADAccount -Identity $login

# Vérification : le compte est maintenant actif (Enabled = True)
Get-ADUser -Identity $login | Select-Object SamAccountName, Enabled
