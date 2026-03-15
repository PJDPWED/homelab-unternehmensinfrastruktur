# ============================================================
# Skript  : 04_create-users-hr.ps1
# Zweck   : Erstellt 10 Benutzer in der OU HR
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

$OUPath   = "OU=HR,DC=homelab,DC=local"
$Domain   = "homelab.local"
$Anzahl   = 10
$Erstellt = 0

Write-Host "`n=== Erstelle $Anzahl HR-Benutzer ===" -ForegroundColor Cyan

for ($i = 1; $i -le $Anzahl; $i++) {
    $Username = "hr.user$i"
    $Password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force

    try {
        New-ADUser `
            -Name                 $Username `
            -GivenName            "HR" `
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

Write-Host "`n[DONE] $Erstellt HR-Benutzer erstellt.`n" -ForegroundColor Cyan
