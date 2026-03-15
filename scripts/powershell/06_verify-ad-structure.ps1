# ============================================================
# Skript  : 06_verify-ad-structure.ps1
# Zweck   : Überprüft OUs und Benutzerzahlen in AD
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

Write-Host "`n=== Active Directory Verifikation ===" -ForegroundColor Cyan
Write-Host "    Domäne: homelab.local`n" -ForegroundColor Gray

$OUs = [ordered]@{
    "Sales"      = "OU=Sales,DC=homelab,DC=local"
    "IT"         = "OU=IT,DC=homelab,DC=local"
    "HR"         = "OU=HR,DC=homelab,DC=local"
    "Management" = "OU=Management,DC=homelab,DC=local"
}

$Gesamt = 0

foreach ($OU in $OUs.GetEnumerator()) {
    $Anzahl  = (Get-ADUser -Filter * -SearchBase $OU.Value | Measure-Object).Count
    $Gesamt += $Anzahl
    Write-Host ("    {0,-14}: {1,3} Benutzer" -f $OU.Key, $Anzahl) -ForegroundColor Green
}

Write-Host ("    {0}" -f ("-" * 28)) -ForegroundColor Gray
Write-Host ("    {0,-14}: {1,3} Benutzer" -f "Gesamt", $Gesamt) -ForegroundColor Yellow

if ($Gesamt -eq 87) {
    Write-Host "`n    [OK] Alle 87 Benutzer vorhanden. Verifikation erfolgreich.`n" -ForegroundColor Green
} else {
    Write-Warning "`n    [!!] Erwartet: 87 | Gefunden: $Gesamt – Bitte Skripte erneut prüfen.`n"
}
