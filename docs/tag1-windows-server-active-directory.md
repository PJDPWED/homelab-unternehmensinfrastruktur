# Tag 1 – Windows Server 2022 & Active Directory

**Datum:** 17.02.2026
**Projektphase:** Tag 1 von 5

---

## Zielsetzung

Aufbau des Domain Controllers als Herzstück der gesamten Infrastruktur.

Ziele:
- Drei virtuelle Maschinen in VirtualBox korrekt konfigurieren
- Windows Server 2022 installieren und als Domain Controller einrichten
- Active Directory Domain Services (AD DS) installieren
- Domäne `homelab.local` erstellen
- 87 Benutzer automatisiert per PowerShell erstellen

---

## 2.1 VirtualBox – Grundkonfiguration

### Ausgangslage (fehlerhaft)

Beim ersten Start der VMs wurden folgende Fehlkonfigurationen festgestellt:

| VM | Problem |
|----|---------|
| Ubuntu | 9,7 GB RAM – stark überdimensioniert |
| Kali Linux | 7 GB RAM – überdimensioniert für einen Client, Netzwerkmodus war „Bridged" statt Host-Only |
| Windows Server | 5 GB RAM – zu wenig für einen Domain Controller, nur NAT-Adapter konfiguriert |

### Lösung – RAM-Zuweisung korrigiert

| VM | RAM vorher | RAM nachher |
|----|-----------|------------|
| Windows Server (DC) | 5 GB | 6.144 MB |
| Ubuntu (Docker/Monitoring) | 9,7 GB | 4.096 MB |
| Kali Linux (Client/Security) | 7 GB | 2.048 MB |

### Lösung – Netzwerkkonfiguration

Jede VM erhielt zwei Netzwerkadapter:
- **Adapter 1:** NAT → Internetzugang
- **Adapter 2:** Host-Only Adapter → internes VM-Netzwerk

> ⚠️ IP-Adressen werden in dieser Dokumentation nicht veröffentlicht.
> Verwende dein eigenes Host-Only-Netzwerk und weise den VMs statische IPs zu.

**Ergebnis:** Stabile interne Kommunikation über Host-Only sowie Internetzugriff über NAT sichergestellt.

---

## 2.2 Windows Server 2022 – Installation und Grundkonfiguration

### Durchgeführte Schritte

1. Installation von Windows Server 2022 Standard (Desktop Experience)
   - GUI-Version gewählt – Core-Version bewusst vermieden (für Einsteiger empfohlen)
2. Hostname geändert: `WIN-NNHNSRL4IVG` → `DC01`
3. Statische IP-Adresse konfiguriert (Host-Only Adapter)
4. DNS-Server auf `127.0.0.1` gesetzt (DC beantwortet eigene DNS-Anfragen)

```powershell
# Statische IP-Adresse konfigurieren (Beispiel – eigene IP einsetzen)
netsh interface ip set address name="Ethernet 2" static <DEINE-DC-IP> 255.255.255.0
```

> 💡 **Hinweis zu Ctrl+Alt+Delete in VirtualBox:**
> In einer VM funktioniert Ctrl+Alt+Delete nicht direkt.
> Lösung: Menü → Input → Keyboard → Insert Ctrl+Alt+Delete

**Ergebnis:** Server Manager sichtbar, Hostname `DC01` gesetzt, statische IP konfiguriert.

---

## 2.3 Active Directory Domain Services (AD DS)

### Problem beim ersten Installationsversuch

Beim ersten Versuch war die Schaltfläche „Installieren" deaktiviert.

**Ursache:** Die AD DS-Rolle wurde nicht korrekt im Assistenten ausgewählt.

**Lösung:** Neustart des Assistenten mit korrekter Rollenauswahl (AD DS inklusive Group Policy Management und PowerShell-Modulen).

### Installation der AD DS-Rolle

```powershell
# AD DS Rolle installieren inklusive Verwaltungstools
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```

### Domain Controller Promotion

Die Promotion zum Domain Controller erfolgte über den grafischen Assistenten (Server Manager → „Add new forest"):

**Domänenkonfiguration:**
- Domänenname: `homelab.local`
- Funktionsebene: Windows Server 2022
- DSRM-Kennwort: *(nicht öffentlich)*

Nach Abschluss der Konfiguration wurde ein automatischer Neustart durchgeführt — dieses Verhalten ist systembedingtes Standardverhalten und kein Fehler.

**Ergebnis:** Erfolgreiche Anmeldung möglich mit `HOMELAB\Administrator`

---

## 2.4 PowerShell-Automatisierung – 87 Benutzer erstellen

### Herausforderung

Die PowerShell-Skripte mussten mit administrativen Rechten ausgeführt werden. Ohne diese Rechte schlugen alle Befehle fehl.

**Lösung:** PowerShell immer als Administrator starten (Rechtsklick → „Als Administrator ausführen").

### Schritt 1 – Organisationseinheiten erstellen

```powershell
New-ADOrganizationalUnit -Name "Sales"      -Path "DC=homelab,DC=local"
New-ADOrganizationalUnit -Name "IT"         -Path "DC=homelab,DC=local"
New-ADOrganizationalUnit -Name "HR"         -Path "DC=homelab,DC=local"
New-ADOrganizationalUnit -Name "Management" -Path "DC=homelab,DC=local"
```

### Schritt 2 – 52 Benutzer in der OU Sales erstellen

```powershell
for ($i = 1; $i -le 52; $i++) {
    $username = "sales.user$i"
    $password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force
    New-ADUser `
        -Name                  $username `
        -GivenName             "Sales" `
        -Surname               "User$i" `
        -SamAccountName        $username `
        -UserPrincipalName     "$username@homelab.local" `
        -Path                  "OU=Sales,DC=homelab,DC=local" `
        -AccountPassword       $password `
        -Enabled               $true `
        -ChangePasswordAtLogon $true
}
```

### Schritt 3 – 20 Benutzer in der OU IT erstellen

```powershell
for ($i = 1; $i -le 20; $i++) {
    $username = "it.user$i"
    $password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force
    New-ADUser `
        -Name                  $username `
        -GivenName             "IT" `
        -Surname               "User$i" `
        -SamAccountName        $username `
        -UserPrincipalName     "$username@homelab.local" `
        -Path                  "OU=IT,DC=homelab,DC=local" `
        -AccountPassword       $password `
        -Enabled               $true `
        -ChangePasswordAtLogon $true
}
```

### Schritt 4 – 10 Benutzer in der OU HR erstellen

```powershell
for ($i = 1; $i -le 10; $i++) {
    $username = "hr.user$i"
    $password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force
    New-ADUser `
        -Name                  $username `
        -GivenName             "HR" `
        -Surname               "User$i" `
        -SamAccountName        $username `
        -UserPrincipalName     "$username@homelab.local" `
        -Path                  "OU=HR,DC=homelab,DC=local" `
        -AccountPassword       $password `
        -Enabled               $true `
        -ChangePasswordAtLogon $true
}
```

### Schritt 5 – 5 Benutzer in der OU Management erstellen

```powershell
for ($i = 1; $i -le 5; $i++) {
    $username = "mgr.user$i"
    $password = ConvertTo-SecureString "P@ssw0rd$i" -AsPlainText -Force
    New-ADUser `
        -Name                  $username `
        -GivenName             "Manager" `
        -Surname               "User$i" `
        -SamAccountName        $username `
        -UserPrincipalName     "$username@homelab.local" `
        -Path                  "OU=Management,DC=homelab,DC=local" `
        -AccountPassword       $password `
        -Enabled               $true `
        -ChangePasswordAtLogon $true
}
```

**Ergebnis:** 87 Benutzer wurden in weniger als 2 Minuten automatisiert erstellt. Eine manuelle Erstellung hätte mehrere Stunden in Anspruch genommen.

---

## 2.5 Überprüfung der Active Directory-Struktur

```powershell
Get-ADUser -Filter * -SearchBase "OU=Sales,DC=homelab,DC=local"      | Measure-Object
Get-ADUser -Filter * -SearchBase "OU=IT,DC=homelab,DC=local"         | Measure-Object
Get-ADUser -Filter * -SearchBase "OU=HR,DC=homelab,DC=local"         | Measure-Object
Get-ADUser -Filter * -SearchBase "OU=Management,DC=homelab,DC=local" | Measure-Object
```

**Ergebnis:** Alle Organisationseinheiten korrekt befüllt. Gesamtanzahl: **87 Benutzer**.

---

## Aufgetretene Probleme & Lösungen

| Problem | Ursache | Lösung |
|---------|---------|--------|
| Falsche RAM-Zuweisung | Unzureichende Ressourcenplanung | RAM-Werte entsprechend der Serverrolle angepasst |
| Keine Netzwerkkommunikation | Fehlender Host-Only-Adapter | Zweiten Netzwerkadapter (Host-Only) hinzugefügt |
| AD DS-Installation fehlgeschlagen | Rolle nicht korrekt ausgewählt | Neuinstallation mit korrekter Rollenauswahl |
| PowerShell-Skripte funktionierten nicht | Keine Administratorrechte | Ausführung als Administrator |
| Neustart nach AD-Promotion | Systembedingtes Verhalten | Automatischen Neustart abgewartet |

---

## Erreichte Meilensteine Tag 1

- ✅ VirtualBox-Umgebung mit 3 VMs konfiguriert
- ✅ Windows Server 2022 als Domain Controller eingerichtet
- ✅ Active Directory Domain Services installiert und konfiguriert
- ✅ Domäne `homelab.local` erstellt
- ✅ 4 Organisationseinheiten angelegt (Sales, IT, HR, Management)
- ✅ 87 Benutzer automatisiert per PowerShell erstellt
- ✅ Netzwerkkommunikation zwischen allen VMs sichergestellt

## Verwendete Technologien

- Oracle VirtualBox 7.x
- Windows Server 2022 Standard
- Active Directory Domain Services
- PowerShell 5.1
- DNS / DHCP

---

## Ausblick Tag 2

- Konfiguration einer statischen IP-Adresse für Ubuntu
- DNS-Anbindung an den Windows Domain Controller
- Installation von Realmd und SSSD
- Einrichtung der Kerberos-Authentifizierung
- Domain-Join und Testanmeldung eines Domänenbenutzers
