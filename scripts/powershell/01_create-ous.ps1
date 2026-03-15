# ============================================================
# Skript  : 01_create-ous.ps1
# Zweck   : Erstellt alle Organisationseinheiten in AD
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

$Domain = "DC=homelab,DC=local"
$OUs    = @("Sales", "IT", "HR", "Management")

Write-Host "`n=== Organisationseinheiten erstellen ===" -ForegroundColor Cyan

foreach ($OU in $OUs) {
    try {
        New-ADOrganizationalUnit -Name $OU -Path $Domain -ErrorAction Stop
        Write-Host "  [OK] OU '$OU' erstellt." -ForegroundColor Green
    }
    catch {
        Write-Warning "  [!!] OU '$OU' existiert bereits oder Fehler: $_"
    }
}

Write-Host "`n[DONE] Alle OUs wurden verarbeitet.`n" -ForegroundColor Cyan
