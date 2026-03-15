# Tag 4 – Grafana & Prometheus Monitoring

**Datum:** 20.02.2026
**Projektphase:** Tag 4 von 5

---

## Zielsetzung

Implementierung einer zentralen Monitoring-Infrastruktur mit Prometheus und Grafana zur Echtzeit-Überwachung aller Systemkomponenten.

Überwacht werden:
- Ubuntu Host (CPU, RAM, Disk, Network)
- Docker-Container
- Windows Server 2022
- Prometheus selbst

Ziel: Simulation eines produktionsnahen Monitoringsystems mit zentraler Visualisierung.

---

## Verwendete Technologien

| Technologie | Version | Zweck |
|-------------|---------|-------|
| Prometheus | Latest | Metriken-Sammlung |
| Grafana | Latest | Dashboard-Visualisierung |
| Node Exporter | 1.7.0 | Ubuntu-Systemmetriken |
| Windows Exporter | 0.25.1 | Windows-Server-Metriken |
| Docker | 29.2.1 | Container-Plattform |
| Ubuntu 22.04 | – | Monitoring-Host |
| Windows Server 2022 | – | Überwachtes System |

---

## 3.1 Deployment von Prometheus & Grafana

### Docker Compose File erstellen

Vollständige Konfiguration → siehe [`configs/prometheus/docker-compose.yml`](../configs/prometheus/docker-compose.yml)

**Übersicht der Konfiguration:**
- Eigenes Bridge-Netzwerk für den Monitoring-Stack
- Persistente Volumes für Prometheus-Daten und Grafana-Daten
- Restart-Policy: `unless-stopped`
- Prometheus und Grafana laufen isoliert im Monitoring-Netzwerk

### Problem – Prometheus startet nicht

**Fehlermeldung:** `Error: open /prometheus: is a directory`

**Ursache:** Im Volume-Pfad der `docker-compose.yml` wurde ein Verzeichnis statt einer Datei angegeben.

**Lösung:** Absoluten Pfad zur `prometheus.yml` verwendet:
```yaml
volumes:
  - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
```

### Problem – YAML-Fehler in der Konfiguration

**Ursache:** Die `prometheus.yml` wurde versehentlich als Verzeichnis erstellt statt als Datei.

**Lösung:** Datei gelöscht und neu erstellt:
```bash
rm -rf prometheus.yml
nano prometheus.yml
```

### Problem – Port 9090 belegt

**Ursache:** Ein alter Prometheus-Container lief noch im Hintergrund.

**Lösung:**
```bash
docker ps -a
docker rm -f <alter-container-name>
```

### Problem – Port 3000 blockiert

**Ursache:** Ein bestehender Grafana-Container lief bereits.

**Lösung:**
```bash
docker restart grafana
```

### Container starten

```bash
cd ~/monitoring
docker compose up -d

# Status prüfen
docker compose ps
```

**Ergebnis:** Prometheus und Grafana laufen isoliert im Monitoring-Netzwerk ✅

---

## 3.2 Prometheus-Konfiguration

Vollständige Konfiguration → siehe [`configs/prometheus/prometheus.yml`](../configs/prometheus/prometheus.yml)

**Scrape-Intervall:** 15 Sekunden

**Monitoring-Ziele:**
- Prometheus selbst (intern)
- Ubuntu Host über Node Exporter (Port 9100)
- Docker Metrics (Port 9323)
- Windows Server über Windows Exporter (Port 9182)

---

## 3.3 Node Exporter auf Ubuntu

### Installation

```bash
# Binary herunterladen
wget https://github.com/prometheus/node_exporter/releases/download/v1.7.0/node_exporter-1.7.0.linux-amd64.tar.gz

# Entpacken
tar xvfz node_exporter-1.7.0.linux-amd64.tar.gz

# Binary verschieben
sudo mv node_exporter-1.7.0.linux-amd64/node_exporter /usr/local/bin/
```

### Systemd-Service erstellen

```bash
sudo nano /etc/systemd/system/node_exporter.service
```

```ini
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=nobody
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target
```

```bash
# Service aktivieren und starten
sudo systemctl daemon-reload
sudo systemctl enable node_exporter
sudo systemctl start node_exporter
```

### Problem – Node Exporter „connection refused"

**Ursache:** Der Dienst war nicht gestartet.

**Lösung:**
```bash
sudo systemctl start node_exporter
sudo systemctl status node_exporter
# Active: running ✅
```

### Metriken-Endpoint verifizieren

```bash
curl http://localhost:9100/metrics | head -20
# node_cpu_seconds_total{...} ✅
```

**Erfasste Metriken:** CPU-Auslastung, RAM-Nutzung, Disk-IO, Filesystem, Netzwerk, Load Average

---

## 3.4 Docker-Metriken aktivieren

### daemon.json konfigurieren

```bash
sudo nano /etc/docker/daemon.json
```

```json
{
  "metrics-addr": "0.0.0.0:9323",
  "experimental": true
}
```

### Problem – Docker-Metriken fehlen in Prometheus

**Ursache:** Das `experimental`-Flag fehlte in der `daemon.json`.

**Lösung:** Flag hinzugefügt, Docker neu gestartet:
```bash
sudo systemctl restart docker
```

**Ergebnis:** Container-Metriken auf Port 9323 verfügbar ✅

---

## 3.5 Windows Exporter auf Windows Server 2022

### Installation

Windows Exporter wurde als MSI installiert (Version 0.25.1).

```powershell
# MSI starten und Standard-Installation durchführen
# Dienst wird automatisch registriert

# Dienst-Status prüfen
Get-Service windows_exporter
# Status: Running ✅
```

### Firewall-Regel erstellen

```powershell
New-NetFirewallRule `
  -DisplayName "Windows Exporter" `
  -Direction Inbound `
  -Protocol TCP `
  -LocalPort 9182 `
  -Action Allow
```

### Problem – Windows Exporter nicht erreichbar

**Ursache:** Windows-Firewall blockierte Port 9182.

**Lösung:** Firewall-Regel erstellt (siehe oben).

**Ergebnis:** Windows Exporter erreichbar auf Port 9182 ✅

**Erfasste Metriken:** CPU-Auslastung, RAM-Nutzung, Disk-Performance, Prozessanzahl, System-Uptime

---

## 3.6 Grafana-Konfiguration

### Zugang

```
URL:      http://<UBUNTU-IP>:3000
Benutzer: admin
Passwort: admin (beim ersten Login ändern)
```

### Prometheus als Data Source hinzufügen

1. Grafana öffnen → Configuration → Data Sources
2. „Add data source" → Prometheus auswählen
3. URL eingeben: `http://prometheus:9090`
   > ⚠️ Container-interne URL verwenden, nicht `localhost`!
4. „Save & Test" klicken

**Status:** `Data source is working` ✅

### Problem – Grafana Data Source Fehler

**Ursache:** `http://localhost:9090` als URL verwendet — Grafana lief im Container und konnte `localhost` nicht auf Prometheus auflösen.

**Lösung:** Container-internen Servicenamen verwendet: `http://prometheus:9090`

### Dashboard importieren

1. Grafana → Dashboards → Import
2. Dashboard-ID eingeben: **1860** (Node Exporter Full)
3. Prometheus als Data Source auswählen
4. Import bestätigen

### Eigene Panels mit PromQL

```promql
# CPU-Auslastung in %
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# RAM-Nutzung in GB
(node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / 1024 / 1024 / 1024

# Netzwerk eingehend (Bytes/s)
rate(node_network_receive_bytes_total[5m])

# Disk-Auslastung in %
100 - ((node_filesystem_avail_bytes / node_filesystem_size_bytes) * 100)
```

---

## Aufgetretene Probleme & Lösungen

| Problem | Ursache | Lösung |
|---------|---------|--------|
| Prometheus startet nicht | Falscher Volume-Pfad | Absoluten Pfad verwendet |
| YAML-Fehler | Konfigurationsdatei war ein Verzeichnis | Datei neu erstellt |
| Port 9090 belegt | Alter Container aktiv | Container entfernt |
| Port 3000 blockiert | Bestehender Grafana-Container | Neustart durchgeführt |
| Windows Exporter nicht erreichbar | Windows-Firewall | Firewall-Regel erstellt |
| Node Exporter „connection refused" | Dienst nicht gestartet | `systemctl start` |
| Docker-Metriken fehlen | Experimental-Flag fehlte | `daemon.json` korrigiert |
| Grafana Data Source Fehler | Falsche URL (`localhost`) | `http://prometheus:9090` verwendet |

> 💡 **Wichtigster Lerneffekt:** Monitoring-Probleme sind oft Netzwerk- oder Pfadprobleme. Systematisches Prüfen ist entscheidend.

---

## Monitoring-Übersicht

| Ziel | Exporter | Port | Metriken |
|------|----------|------|----------|
| Ubuntu Host | Node Exporter 1.7.0 | 9100 | CPU, RAM, Disk, Network |
| Docker | Docker Engine | 9323 | Container-Ressourcen |
| Windows Server | Windows Exporter 0.25.1 | 9182 | CPU, RAM, Disk, Prozesse |
| Prometheus | Intern | 9090 | Target-Status |

---

## Ergebnisse Verifikation

| Komponente | Port | Status |
|------------|------|--------|
| Prometheus | 9090 | ✅ Running |
| Grafana | 3000 | ✅ Running |
| Node Exporter | 9100 | ✅ Running |
| Docker Metrics | 9323 | ✅ Running |
| Windows Exporter | 9182 | ✅ Running |

---

## Dashboard-Elemente

Erstelle Visualisierungen:
- CPU-Auslastung (Ubuntu & Windows)
- RAM-Nutzung
- Festplattenauslastung
- Netzwerk-Traffic
- Docker-Container-Anzahl
- System-Last (Load Average)
- Prozessanzahl
- Uptime aller Systeme

---

## Erreichte Meilensteine Tag 4

- ✅ Prometheus und Grafana laufen als Docker-Container
- ✅ Alle 4 Targets mit Status „UP" in Prometheus
- ✅ Node Exporter läuft auf Ubuntu
- ✅ Docker Metrics verfügbar
- ✅ Windows Exporter erreichbar
- ✅ Grafana-Dashboards aktualisieren sich in Echtzeit
- ✅ PromQL-Abfragen erfolgreich

---

## Fazit Tag 4

Tag 4 erweitert das Projekt von Logging zu vollständigem Infrastruktur-Monitoring. Vertiefte Kompetenzen: PromQL, Exporter-Integration, Firewall- und Port-Management, Docker-Netzwerke, persistente Container-Datenhaltung. Das System entspricht einer produktionsnahen Monitoring-Architektur.

---

## Ausblick Tag 5

- Sicherheitssimulation mit Kali Linux
- Port-Scans und Netzwerkerkundung
- Simulation fehlgeschlagener Anmeldeversuche
- Analyse der Ereignisse im Windows Security Log
- Validierung der Monitoring-Reaktion während eines Angriffs
