# ============================================================
# Skript  : 05_create-users-management.ps1
# Zweck   : Erstellt 5 Benutzer in der OU Management
# Autor   : Akram
# Datum   : 17.02.2026
# ============================================================

#Requires -Modules ActiveDirectory
#Requires -RunAsAdministrator

$OUPath   = "OU=Management,DC=homelab,DC=local"
$Domain   = "homelab.local"
$Anzahl   = 5
$Erstellt = 0

Write-Host "`n=== Erstelle $Anzahl Management-Benutzer ===" -ForegroundColor Cyan

for ($i = 1; $i -le $Anzahl; $i++) {
    $Username = "mgr.user$i"
    $Password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force

    try {
        New-ADUser `
            -Name                 $Username `
            -GivenName            "Manager" `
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

Write-Host "`n[DONE] $Erstellt Management-Benutzer erstellt.`n" -ForegroundColor Cyan
