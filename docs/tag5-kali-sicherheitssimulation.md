# Tag 5 – Kali Linux & Sicherheitssimulation

**Datum:** 20.02.2026
**Projektphase:** Tag 5 von 5

---

## Zielsetzung

Simulation realer Angriffsszenarien auf die Homelab-Umgebung zur Überprüfung der implementierten Sicherheits- und Monitoring-Infrastruktur.

Ziele:
- Durchführung von Port-Scans und Netzwerkerkundung
- Simulation fehlgeschlagener Anmeldeversuche
- Analyse der Ereignisse im Windows Security Log
- Validierung der Erkennung durch Logging- und Monitoring-Systeme

> ⚠️ **Wichtiger Hinweis:** Alle Angriffssimulationen wurden ausschließlich gegen eigene, kontrollierte Systeme in einer isolierten Laborumgebung durchgeführt. Das Durchführen solcher Tests gegen fremde Systeme ist illegal.

---

## Verwendete Technologien

| Technologie | Version | Zweck |
|-------------|---------|-------|
| Kali Linux | 2024.x | Angriffssimulation |
| Nmap | 7.95 | Port-Scans |
| Netcat | 1.10 | Verbindungsanalyse |
| Windows Event Viewer | – | Sicherheitsanalyse |
| Windows Server 2022 | – | Zielsystem |
| Ubuntu 22.04 | – | Sekundäres Ziel |

---

## 3.1 Netzwerkerkundung (Reconnaissance)

### Zielsystem

Windows Server DC01

### Schritt 1 – Erreichbarkeit prüfen (Ping)

```bash
ping <DC-IP>
```

### Schritt 2 – Vollständiger TCP Port-Scan (alle 65.535 Ports)

```bash
nmap -p- <DC-IP>
```

### Ergebnis – Erkannte Dienste

| Port | Dienst | Bewertung |
|------|--------|-----------|
| 53 | DNS | ✅ Normal für Domain Controller |
| 88 | Kerberos | ✅ Normal für Domain Controller |
| 389 | LDAP | ✅ Normal für Domain Controller |
| 445 | SMB | ✅ Normal für Domain Controller |
| 3269 | Global Catalog SSL | ✅ Normal für Domain Controller |
| Weitere | RPC-Dienste | ✅ Normal für Domain Controller |

**Bewertung:** Erkannte Ports entsprechen einem Domain Controller und stellen kein Fehlverhalten dar. Alle offenen Ports sind für den AD-Betrieb funktional notwendig.

---

## 3.2 Dienst- und Zugriffstests

### RDP-Test (Port 3389)

```bash
nc -zv <DC-IP> 3389
```

**Ergebnis:** Verbindung abgelehnt — Windows-Firewall blockiert RDP korrekt ✅

### SSH-Test auf Ubuntu

```bash
nc -zv <UBUNTU-IP> 22
```

**Ergebnis:** Verbindung abgelehnt — SSH nicht exponiert ✅

### SMB-Test (Port 445)

```bash
nc -zv <DC-IP> 445
```

**Ergebnis:** Erreichbar — für Active Directory-Funktion notwendig ✅

**Fazit:** Nicht benötigte Dienste sind nicht exponiert. Firewall-Regeln greifen korrekt.

---

## 3.3 Simulation fehlgeschlagener Anmeldeversuche

Mehrere absichtlich fehlgeschlagene Netzwerk-Anmeldeversuche wurden erzeugt, um die Sicherheitsereignis-Protokollierung zu testen.

**Ziel:** Überprüfung, ob Fehlversuche im Windows Security Log korrekt protokolliert werden und das Monitoring reagiert.

---

## 4. Analyse im Windows Event Viewer

Nach der Simulation wurden im Security-Log folgende Ereignisse analysiert:

| Event ID | Beschreibung | Anzahl |
|----------|-------------|--------|
| 4625 | Fehlgeschlagene Anmeldung | >200 |
| 5152 | Paket blockiert (Windows Filtering Platform) | >8.000 |
| 5157 | Verbindung blockiert | >4.000 |
| 4648 | Anmeldung mit expliziten Anmeldeinformationen | >50 |
| 4688 | Prozesserstellung | >100 |
| **Gesamt** | | **>16.000 Security Events** |

---

### Detailanalyse – Event ID 4625 (Fehlgeschlagene Anmeldung)

```
Ereignis-ID:   4625
Konto:         Administrator
Quell-IP:      <Kali-IP> (Kali Linux)
Anmeldetyp:    3 (Netzwerk)
Status:        Falscher Benutzername oder Passwort
```

**Interpretation:** Brute-Force-Simulation korrekt protokolliert. Die Quell-IP des Angreifers ist im Log sichtbar — in einer realen Umgebung wäre dies die Grundlage für eine automatische Sperrung (z. B. durch Account Lockout Policy oder IPS).

---

### Detailanalyse – Event ID 5152 (Paket blockiert)

```
Ereignis-ID:   5152
Quelle:        <Kali-IP>
Zielport:      3389
Protokoll:     TCP
Aktion:        Blockiert durch Kernel-Modus
```

**Interpretation:** Windows Firewall (Windows Filtering Platform) verhindert unautorisierte RDP-Verbindungsversuche auf Kernel-Ebene. Jeder blockierte Scan-Paket wird als eigenes Event protokolliert — daher die hohe Anzahl von >8.000 Events.

---

## 5. Monitoring während der Angriffe (Grafana)

### Beobachtete Veränderungen

| Metrik | Normalbetrieb | Während Angriff |
|--------|--------------|-----------------|
| CPU Windows | 5–10 % | 15–25 % |
| Netzwerk eingehend | <100 KB/s | >1 MB/s |
| Offene Verbindungen | <50 | >500 |
| System-Load Ubuntu | 0.5 | 1.5–2.0 |

**Erkenntnis:** Das Monitoring-System reagiert messbar auf sicherheitsrelevante Ereignisse. Anomalien sind in Grafana deutlich sichtbar und könnten in einer realen Umgebung für automatische Alarmierungen genutzt werden.

---

## 6. Sicherheitsbewertung

### Positive Befunde

- ✅ Nicht benötigte Dienste (RDP, SSH) sind nicht erreichbar
- ✅ Windows Firewall blockiert Scan-Versuche auf Kernel-Ebene
- ✅ Alle Angriffsversuche werden vollständig protokolliert
- ✅ Keine erfolgreiche Kompromittierung
- ✅ Grafana erkennt Angriffs-Anomalien in Echtzeit

### Verbesserungspotenzial

- SMB (445) und LDAP (389) sind offen — funktional notwendig für Active Directory, können aber zusätzlich gehärtet werden
- Mögliche Erweiterungen:
  - **IPS (Intrusion Prevention System)** zur automatischen Reaktion auf Angriffe
  - **Rate Limiting** um Brute-Force-Angriffe zu verlangsamen
  - **Account Lockout Policy** um Konten nach mehreren Fehlversuchen zu sperren
  - **Audit-Optimierung** für granularere Protokollierung

**Wichtige Abwägung:** Zwischen maximaler Sicherheit und Funktionalität muss immer ein Gleichgewicht gefunden werden — insbesondere in AD-Umgebungen, wo bestimmte Ports und Protokolle zwingend notwendig sind.

---

## 7. Gesamtübersicht nach Tag 5

| Tag | Komponente | Status |
|-----|-----------|--------|
| 1 | Windows Server + Active Directory | ✅ Abgeschlossen |
| 2 | Ubuntu Domain Join | ✅ Abgeschlossen |
| 3 | ELK Stack (Logging) | ✅ Abgeschlossen |
| 4 | Prometheus + Grafana (Monitoring) | ✅ Abgeschlossen |
| 5 | Sicherheitssimulation | ✅ Abgeschlossen |

**Projekt vollständig abgeschlossen.**

---

## 8. Projektkennzahlen

| Metrik | Wert |
|--------|------|
| Virtuelle Maschinen | 3 |
| Automatisiert erstellte Benutzer | 87 |
| Docker-Container | 5 |
| Überwachte Systeme | 3 |
| Generierte Security-Events | 16.000+ |
| Projektdauer | 5 Tage |

---

## 9. Technische Kompetenzen (Lernfortschritt)

Durch das Projekt wurden folgende Kompetenzen erworben und vertieft:

**Technisch:**
- Active Directory Planung und Verwaltung
- PowerShell-Automatisierung
- Linux Domain Join (SSSD, Kerberos)
- Docker-Containerisierung
- Monitoring mit Prometheus & Grafana
- Angriffssimulation und Log-Analyse

**Methodisch:**
- Systematische Fehleranalyse
- Strukturierte Dokumentation
- Eigenständige Problemlösung
- Sicherheitsorientiertes Denken

---

## Fazit

Das Homelab-Projekt wurde erfolgreich abgeschlossen und bildet eine vollständige, unternehmensnahe IT-Infrastruktur ab:

- Active Directory Umgebung mit 87 Benutzern
- Linux-Integration über Kerberos
- Zentrale Log-Erfassung via ELK-Stack
- Echtzeit-Monitoring via Prometheus & Grafana
- Angriffssimulation und Ereignisanalyse mit Kali Linux

Das Projekt demonstriert fundierte Kenntnisse in Systemintegration, Monitoring, Containerisierung und IT-Sicherheit — alle Kernkompetenzen eines Fachinformatikers für Systemintegration.
