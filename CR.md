# Compte Rendu

## 1

```PowerShell
# Exercice 1.1 - Déclencheur qui démarre un travail une seule fois
# à un temps bien déterminé, puis création du travail programmé associé.
#
# Remarque : les cmdlets *-ScheduledJob / *-JobTrigger (module PSScheduledJob)
# existent uniquement dans Windows PowerShell 5.1 et nécessitent une console
# lancée en tant qu'administrateur.

$nom = "TP2-UneFois"

# Si le travail existe déjà (exécution précédente), on le supprime
Get-ScheduledJob -Name $nom -ErrorAction SilentlyContinue | Unregister-ScheduledJob

# Déclencheur : une seule fois, dans 5 minutes
$declencheur = New-JobTrigger -Once -At (Get-Date).AddMinutes(5)

Register-ScheduledJob -Name $nom -Trigger $declencheur -ScriptBlock {
    "Travail exécuté une seule fois le $(Get-Date)" |
        Out-File -FilePath "$env:TEMP\TP2-UneFois.log" -Append
}

Get-JobTrigger -Name $nom
```

## 2

```PowerShell
# Exercice 1.2 - Déclencheur qui démarre un travail programmé
# tous les deux jours à 13h.

$nom = "TP2-DeuxJours"

Get-ScheduledJob -Name $nom -ErrorAction SilentlyContinue | Unregister-ScheduledJob

# -Daily avec -DaysInterval 2 => un jour sur deux
$declencheur = New-JobTrigger -Daily -DaysInterval 2 -At "13:00"

Register-ScheduledJob -Name $nom -Trigger $declencheur -ScriptBlock {
    "Exécution (tous les 2 jours à 13h) le $(Get-Date)" |
        Out-File -FilePath "$env:TEMP\TP2-DeuxJours.log" -Append
}

Get-JobTrigger -Name $nom
```

## 3

```PowerShell
# Exercice 1.3 - Déclencheur qui exécute un travail tous les lundis
# et vendredis (le paramètre -At est obligatoire, ici 9h).

$nom = "TP2-LundiVendredi"

Get-ScheduledJob -Name $nom -ErrorAction SilentlyContinue | Unregister-ScheduledJob

$declencheur = New-JobTrigger -Weekly -DaysOfWeek Monday, Friday -At "09:00"

Register-ScheduledJob -Name $nom -Trigger $declencheur -ScriptBlock {
    "Exécution du $((Get-Date).DayOfWeek) le $(Get-Date)" |
        Out-File -FilePath "$env:TEMP\TP2-LundiVendredi.log" -Append
}

Get-JobTrigger -Name $nom
```
