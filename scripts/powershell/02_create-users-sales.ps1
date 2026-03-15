# ============================================================
# Skript  : 02_create-users-sales.ps1
# Zweck   : Erstellt 52 Benutzer in der OU Sales
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

$OUPath   = "OU=Sales,DC=homelab,DC=local"
$Domain   = "homelab.local"
$Anzahl   = 52
$Erstellt = 0
$Fehler   = 0

Write-Host "`n=== Erstelle $Anzahl Sales-Benutzer ===" -ForegroundColor Cyan

for ($i = 1; $i -le $Anzahl; $i++) {
    $Username = "sales.user$i"
    $Password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force

    try {
        New-ADUser `
            -Name                 $Username `
            -GivenName            "Sales" `
            -Surname              "User$i" `
            -SamAccountName       $Username `
            -UserPrincipalName    "$Username@$Domain" `
            -Path                 $OUPath `
            -AccountPassword      $Password `
            -Enabled              $true `
            -ChangePasswordAtLogon $true `
            -ErrorAction Stop

        $Erstellt++
        Write-Host "  [OK] $Username" -ForegroundColor Green
    }
    catch {
        $Fehler++
        Write-Warning "  [!!] $Username – Fehler: $_"
    }
}

Write-Host "`n=== Ergebnis ===" -ForegroundColor Cyan
Write-Host "  Erstellt : $Erstellt" -ForegroundColor Green
Write-Host "  Fehler   : $Fehler`n" -ForegroundColor $(if ($Fehler -gt 0) { "Red" } else { "Green" })
