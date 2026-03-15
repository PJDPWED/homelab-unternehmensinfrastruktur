# ============================================================
# Skript  : 03_create-users-it.ps1
# Zweck   : Erstellt 20 Benutzer in der OU IT
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

$OUPath   = "OU=IT,DC=homelab,DC=local"
$Domain   = "homelab.local"
$Anzahl   = 20
$Erstellt = 0

Write-Host "`n=== Erstelle $Anzahl IT-Benutzer ===" -ForegroundColor Cyan

for ($i = 1; $i -le $Anzahl; $i++) {
    $Username = "it.user$i"
    $Password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force

    try {
        New-ADUser `
            -Name                 $Username `
            -GivenName            "IT" `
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
        Write-Warning "  [!!] $Username – Fehler: $_"
    }
}

Write-Host "`n[DONE] $Erstellt IT-Benutzer erstellt.`n" -ForegroundColor Cyan
