# Tag 2 – Ubuntu Domain Join

**Datum:** 18.02.2026
**Projektphase:** Tag 2 von 5

---

## Zielsetzung

Integration von Ubuntu 22.04 in die bestehende Windows-Domäne `homelab.local`:

- Netzwerkkonfiguration mit statischer IP-Adresse
- DNS-Konfiguration mit dem Windows Domain Controller
- Installation der Domain-Join-Tools
- Einrichtung der Kerberos-Authentifizierung
- Erfolgreicher Domain-Beitritt
- Test der Anmeldung als Domänen-Benutzer

---

## 2.1 Netzwerkkonfiguration unter Ubuntu

### Aufgabe

Konfiguration einer statischen IP-Adresse sowie DNS-Anbindung an den Domain Controller.

### Herausforderung

Die Netzwerkkonfiguration unter Ubuntu erfolgt über **Netplan** (YAML-Dateien). YAML reagiert extrem sensibel auf falsche Einrückungen — bereits ein falsch gesetztes Leerzeichen führt zu Fehlern.

### Schritt 1 – Netzwerkschnittstellen identifizieren

```bash
ip link show
```

Ergebnis der Analyse:
- `enp0s3` → Adapter 1 (NAT) – Internetzugang
- `enp0s8` → Adapter 2 (Host-Only) – internes VM-Netzwerk

### Schritt 2 – Netplan-Konfiguration bearbeiten

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: true
    enp0s8:
      dhcp4: no
      addresses:
        - <DEINE-UBUNTU-IP>/24
      nameservers:
        addresses:
          - <DEINE-DC-IP>
          - 8.8.8.8
```

> ⚠️ Konkrete IP-Adressen werden in dieser Dokumentation nicht veröffentlicht.
> Ersetze `<DEINE-UBUNTU-IP>` und `<DEINE-DC-IP>` mit deinen eigenen Werten.

```bash
# Konfiguration anwenden
sudo netplan apply
```

### Problem – Falsche Berechtigungen der YAML-Datei

Netplan gab Warnungen über unsichere Dateiberechtigungen aus.

**Lösung:**
```bash
sudo chmod 600 /etc/netplan/00-installer-config.yaml
sudo chmod 600 /etc/netplan/01-network-manager-all.yaml
```

---

## 2.2 Ping-Test fehlgeschlagen

### Problem

Ping von Ubuntu zum Windows Server schlug fehl:
```
Destination Host Unreachable
100% Packet Loss
```

### Ursache

Die Windows-Firewall blockierte ICMP-Pakete (Ping-Anfragen) standardmäßig.

### Lösung

Windows Defender Firewall temporär deaktiviert:
> Windows Defender Firewall → Turn Windows Defender Firewall on or off → Beide Netzwerke deaktivieren

**Ergebnis nach Lösung:**
```
64 bytes from <DC-IP>: icmp_seq=1 ttl=128 time=0.823 ms
64 bytes from <DC-IP>: icmp_seq=2 ttl=128 time=0.775 ms
17 packets transmitted, 17 received, 0% packet loss
```

---

## 2.3 DNS-Konfiguration

### Aufgabe

Ubuntu muss den Windows Domain Controller als primären DNS-Server verwenden, damit die Domäne `homelab.local` korrekt aufgelöst wird.

### Problem

Standardmäßig nutzte Ubuntu `127.0.0.53` (systemd-resolved) als DNS-Server. Dadurch konnte `homelab.local` nicht aufgelöst werden.

**DNS-Prüfung:**
```bash
cat /etc/resolv.conf
# Ausgabe: nameserver 127.0.0.53  ← nicht geeignet für AD-DNS
```

### Lösung – systemd-resolved deaktivieren

```bash
sudo systemctl stop systemd-resolved
sudo systemctl disable systemd-resolved
```

### DNS manuell konfigurieren

```bash
sudo sh -c 'echo "nameserver <DEINE-DC-IP>" > /etc/resolv.conf'
sudo sh -c 'echo "nameserver 8.8.8.8" >> /etc/resolv.conf'
```

### DNS-Test

```bash
nslookup homelab.local
```

**Ergebnis:**
```
Server:  <DC-IP>
Address: <DC-IP>#53

Name:    homelab.local
Address: <DC-IP>
```

DNS-Auflösung erfolgreich ✅

---

## 2.4 Installation der Domain-Join-Tools

```bash
# Paketliste aktualisieren
sudo apt update

# Alle erforderlichen Tools installieren
sudo apt install -y realmd sssd sssd-tools libnss-sss libpam-sss adcli \
  samba-common-bin oddjob oddjob-mkhomedir packagekit krb5-user
```

---

## 2.5 Kerberos-Konfiguration

### Problem

Fehlermeldung: `Cannot find KDC for realm HOMELAB.LOCAL`

Der Domain Controller (KDC – Key Distribution Center) wurde von Ubuntu nicht automatisch erkannt.

### Lösung – krb5.conf manuell konfigurieren

```bash
sudo nano /etc/krb5.conf
```

```ini
[libdefaults]
    default_realm    = HOMELAB.LOCAL
    dns_lookup_kdc   = true
    dns_lookup_realm = false
    ticket_lifetime  = 24h
    renew_lifetime   = 7d
    forwardable      = true

[realms]
    HOMELAB.LOCAL = {
        kdc          = dc01.homelab.local
        admin_server = dc01.homelab.local
    }

[domain_realm]
    .homelab.local = HOMELAB.LOCAL
    homelab.local  = HOMELAB.LOCAL
```

### Kerberos-Test

```bash
kinit Administrator@HOMELAB.LOCAL
# Passwort eingeben

klist
# Kerberos-Ticket erfolgreich erhalten ✅
```

---

## 2.6 Domain-Beitritt

### Domäne entdecken

```bash
realm discover homelab.local
```

### Problem – Syntax-Fehler beim realm join

Erster Versuch schlug fehl wegen eines Leerzeichens nach `--user=`:

```bash
# FALSCH:
sudo realm join --user= Administrator homelab.local

# RICHTIG:
sudo realm join --user=Administrator homelab.local
```

### Zusätzliches Problem – Groß-/Kleinschreibung

Die Domäne wurde zunächst als `HOMELAB.LOCAL` statt `homelab.local` angegeben — dies führte ebenfalls zu einem Fehler. Korrekte Verwendung: `homelab.local` (Kleinbuchstaben).

### Erfolgreiche Ausführung

```bash
sudo realm join --user=Administrator homelab.local
# Passwort: <Administrator-Passwort>
```

**Ausgabe:**
```
* Successfully enrolled machine in realm
```

---

## 2.7 Überprüfung des Domain-Beitritts

```bash
realm list
```

**Ausgabe:**
```
homelab.local
  type:           kerberos
  realm-name:     HOMELAB.LOCAL
  domain-name:    homelab.local
  configured:     kerberos-member
  server-software: active-directory
  client-software: sssd
  login-formats:  %U@homelab.local
  login-policy:   allow-realm-logins
```

### Benutzerauflösung testen

```bash
id sales.user1@homelab.local
```

**Ausgabe:**
```
uid=<UID>(sales.user1@homelab.local) gid=<GID> groups=<GID>
```

Benutzer wird korrekt aufgelöst ✅

---

## 2.8 Login als Domänen-Benutzer testen

```bash
sudo su - sales.user1@homelab.local
```

**Ausgabe:**
```
sales.user1@homelab.local@<hostname>:/home/<lokaler-user>$
```

Anmeldung erfolgreich ✅

---

## 2.9 Home-Verzeichnis einrichten

### Problem

Das Home-Verzeichnis für den Domänen-Benutzer wurde nicht automatisch erstellt.

### Lösung

```bash
sudo mkdir -p /home/sales.user1
sudo chown sales.user1@homelab.local /home/sales.user1
sudo chmod 700 /home/sales.user1

# Erneuter Login-Test
sudo su - sales.user1@homelab.local
pwd
# Ausgabe: /home/sales.user1 ✅
```

---

## Zeitleiste der Herausforderungen

| Schritt | Problem | Lösung |
|---------|---------|--------|
| 1 | Falsche Netplan-YAML-Einrückung | Korrekte Einrückung (2/4/6 Spaces) |
| 2 | Kein Ping zum Windows Server | Windows-Firewall temporär deaktiviert |
| 3 | DNS zeigt auf 127.0.0.53 | systemd-resolved deaktiviert |
| 4 | Kerberos findet KDC nicht | krb5.conf manuell konfiguriert |
| 5 | realm join Syntax-Fehler | Kein Leerzeichen nach `--user=` |
| 6 | Groß-/Kleinschreibung der Domäne | `homelab.local` korrekt verwendet |
| 7 | Home-Verzeichnis fehlt | Manuell mit mkdir/chown erstellt |

---

## Befehlsreferenz Tag 2

```bash
# Netzwerk
ip link show
ip a show enp0s8
sudo netplan apply
sudo chmod 600 /etc/netplan/*.yaml

# DNS
cat /etc/resolv.conf
sudo systemctl disable systemd-resolved
nslookup homelab.local
ping <DC-IP>

# Domain-Join Tools
sudo apt install -y realmd sssd sssd-tools adcli krb5-user

# Domain-Join
realm discover homelab.local
sudo realm join --user=Administrator homelab.local
realm list

# Kerberos
sudo nano /etc/krb5.conf
kinit Administrator@HOMELAB.LOCAL
klist

# Benutzer-Tests
id sales.user1@homelab.local
sudo su - sales.user1@homelab.local
sudo mkdir -p /home/sales.user1
sudo chown sales.user1@homelab.local /home/sales.user1
```

---

## Erreichte Meilensteine Tag 2

- ✅ Statische IP für Ubuntu konfiguriert
- ✅ DNS auf Windows Domain Controller umgestellt
- ✅ Erfolgreicher Ping-Test (0% Packet Loss)
- ✅ Realmd und SSSD installiert
- ✅ Kerberos korrekt konfiguriert
- ✅ Ubuntu der Domäne `homelab.local` beigetreten
- ✅ Domänen-Benutzer korrekt aufgelöst
- ✅ Login als `sales.user1@homelab.local` erfolgreich
- ✅ Home-Verzeichnis eingerichtet

## Verwendete Technologien

- Ubuntu 22.04 LTS
- Netplan
- systemd-resolved
- Realmd
- SSSD
- Kerberos
- ADCLI

---

## Fazit Tag 2

Ubuntu ist vollständig in die Windows-Domäne `homelab.local` integriert. Die größten Herausforderungen waren die DNS-Konfiguration (Deaktivierung von systemd-resolved), die manuelle Kerberos-Konfiguration und ein Syntax-Fehler beim realm-Befehl. Alle Probleme wurden systematisch analysiert und behoben.

---

## Ausblick Tag 3

- Installation von Docker auf Ubuntu
- Einrichtung des ELK-Stacks (Elasticsearch, Logstash, Kibana) als Container
- Weiterleitung von Windows-Logs an ELK
- Erstellung zentraler Log-Dashboards
