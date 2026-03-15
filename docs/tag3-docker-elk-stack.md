# Tag 3 – Docker & ELK Stack

**Datum:** 19.02.2026
**Projektphase:** Tag 3 von 5

---

## Zielsetzung

Aufbau einer zentralen Logging-Infrastruktur mittels ELK-Stack zur Erfassung, Verarbeitung und Visualisierung von Windows-Ereignisprotokollen.

Ziel: Simulation einer realen Unternehmensumgebung mit zentralem Log-Management.

---

## Verwendete Technologien

| Technologie | Version | Zweck |
|-------------|---------|-------|
| Docker | 29.2.1 | Containerisierung |
| Docker Compose | 2.0+ | Orchestrierung |
| Elasticsearch | 8.10.2 | Log-Speicherung & Indizierung |
| Logstash | 8.10.2 | Log-Verarbeitung |
| Kibana | 8.10.2 | Visualisierung |
| Winlogbeat | 8.10.2 | Windows-Log-Sammlung |
| Ubuntu 22.04 | – | Host-System |
| Windows Server 2022 | – | Log-Quelle |

---

## 3.1 Installation von Docker

### Repository hinzufügen und Docker installieren

```bash
# Abhängigkeiten installieren
sudo apt install -y ca-certificates curl gnupg

# Docker GPG-Key hinzufügen
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Repository hinzufügen
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Docker installieren
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### Problem – GPG-Key Fehler

**Fehlermeldung:** `The following signatures couldn't be verified because the public key is not available`

**Lösung:** GPG-Key manuell importiert (siehe Befehle oben).

### Benutzer zur Docker-Gruppe hinzufügen

```bash
sudo usermod -aG docker $USER
newgrp docker
```

### Installation verifizieren

```bash
docker --version
# Docker version 29.2.1 ✅

docker run hello-world
# Hello from Docker! ✅
```

---

## 3.2 Konfiguration des ELK-Stacks

### Arbeitsverzeichnis erstellen

```bash
mkdir ~/elk-stack
cd ~/elk-stack
```

### docker-compose.yml erstellen

Vollständige Konfiguration → siehe [`configs/elk/docker-compose.yml`](../configs/elk/docker-compose.yml)

**Übersicht der Konfiguration:**
- Elasticsearch als Single-Node
- Logstash mit Beats-Input (Port 5044) und TCP-JSON-Input (Port 5000)
- Kibana verbunden mit Elasticsearch
- Persistente Volumes für Elasticsearch-Datenhaltung
- Gemeinsames Bridge-Netzwerk für alle Container

### Container starten

```bash
docker compose up -d
```

### Problem – Container Status „Created" statt „Running"

**Ursache:** Container wurden erstellt, aber nicht gestartet.

**Lösung:**
```bash
docker start elasticsearch logstash kibana
```

### Problem – Port 9200/9300 belegt

**Fehlermeldung:** `Ports are not available: address already in use`

**Diagnose:**
```bash
sudo lsof -i :9200
```

**Lösung:**
```bash
# Hängenden Prozess beenden
sudo kill -9 <PID>
```

### Problem – Port 5601 blockiert

**Ursache:** Lokaler Browser-Prozess belegte den Port.

**Lösung:** Prozess beendet, Docker neu gestartet:
```bash
sudo systemctl restart docker
docker compose up -d
```

### Problem – Permission denied

**Fehlermeldung:** `Got permission denied while trying to connect to the Docker daemon`

**Lösung:**
```bash
sudo systemctl restart docker
# oder Benutzer zur Docker-Gruppe hinzufügen (siehe 3.1)
```

---

## 3.3 Logstash Pipeline

Vollständige Konfiguration → siehe [`configs/elk/logstash.conf`](../configs/elk/logstash.conf)

**Eingänge:**
- Beats (Winlogbeat) → Port 5044
- TCP JSON → Port 5000

**Ausgabe:**
- Elasticsearch mit tagesbasiertem Index: `homelab-YYYY.MM.dd`
- Debug-Ausgabe (stdout) für Entwicklung aktiviert

---

## 3.4 Winlogbeat auf Windows Server 2022

### Konfiguration

Auf dem Windows Domain Controller wurde Winlogbeat installiert und konfiguriert.

**Erfasste Event-Logs:**
- Application
- System
- Security
- PowerShell

**Ziel:** Logstash auf dem Ubuntu-Host (Port 5044)

### Dienst starten

```powershell
# Winlogbeat als Windows-Dienst installieren
.\winlogbeat.exe install

# Dienst starten
Start-Service winlogbeat

# Status prüfen
Get-Service winlogbeat
# Status: Running ✅
```

---

## 3.5 Netzwerktest – Verbindung zu Logstash prüfen

### Problem – Netzwerkfehler

**Ursache:** Falsches Arbeitsverzeichnis beim Starten von Docker Compose.

**Lösung:** Immer aus dem Verzeichnis starten, in dem sich die `docker-compose.yml` befindet.

```bash
cd ~/elk-stack
docker compose up -d
```

### Verbindungstest

```bash
# Port 5044 erreichbar prüfen
nc -zv <UBUNTU-IP> 5044
# Connection succeeded ✅
```

---

## 3.6 Verifikation – ELK Stack läuft

```bash
# Container-Status prüfen
docker compose ps
```

**Erwartete Ausgabe:**
```
NAME            STATUS          PORTS
elasticsearch   Up (healthy)    0.0.0.0:9200->9200/tcp
logstash        Up              0.0.0.0:5044->5044/tcp
kibana          Up              0.0.0.0:5601->5601/tcp
```

### Elasticsearch testen

```bash
curl http://localhost:9200
```

**Ausgabe:** `{"name":"elasticsearch","cluster_name":"homelab",...}` ✅ ("You Know, for Search")

### Kibana testen

```bash
curl -o /dev/null -s -w "%{http_code}" http://localhost:5601
# 200 ✅
```

### Kibana – „not ready" Fehler

**Ursache:** Browser-Cache zeigte alte Fehlermeldung.

**Lösung:** Inkognito-Modus + Hard-Reload (Ctrl+Shift+R)

### Logstash – lauscht auf Port 5044

```bash
netstat -tlnp | grep 5044
# tcp 0 0 0.0.0.0:5044 0.0.0.0:* LISTEN ✅
```

---

## Aufgetretene Probleme & Lösungen

| Problem | Ursache | Lösung |
|---------|---------|--------|
| GPG-Key Fehler | Fehlender Public Key | Manuelle Key-Installation |
| Port 9200/9300 belegt | Hängende Prozesse | `lsof` + `kill` |
| Port 5601 blockiert | Lokaler Browser-Prozess | Prozess beendet |
| Kibana „not ready" | Browser-Cache | Inkognito + Hard-Reload |
| Container Status „Created" | Nicht gestartet | `docker start` |
| Permission denied | Docker-Dienst blockiert | `systemctl restart docker` |
| Netzwerkfehler | Falsches Arbeitsverzeichnis | Korrektes Verzeichnis genutzt |

> 💡 **Wichtiger Lerneffekt:** Systematische Fehleranalyse spart Zeit. Nicht raten – prüfen.

---

## Laufende Dienste nach Tag 3

| Dienst | Port | Status |
|--------|------|--------|
| Elasticsearch | 9200 | ✅ Running |
| Logstash | 5044 | ✅ Running |
| Kibana | 5601 | ✅ Running |
| Grafana (vorbereitet) | 3000 | ✅ Running |
| Prometheus (vorbereitet) | 9090 | ✅ Running |

---

## Erreichte Meilensteine Tag 3

- ✅ Docker 29.2.1 installiert und verifiziert
- ✅ ELK-Stack vollständig als Docker-Container gestartet
- ✅ Elasticsearch antwortet korrekt
- ✅ Kibana erreichbar (HTTP 200)
- ✅ Logstash lauscht auf Port 5044
- ✅ Windows-Events werden erfolgreich indiziert
- ✅ Zentrale Logging-Infrastruktur produktionsbereit

---

## Fazit Tag 3

Tag 3 war technisch anspruchsvoll aber erfolgreich. Besonders wertvoll waren das Arbeiten mit Docker-Containern, die Netzwerk- und Port-Diagnose, Systemd-Dienstverwaltung und das Troubleshooting unter Zeitdruck. Die praktische Fehlerbehebung war ein wesentlicher Lerngewinn.

---

## Ausblick Tag 4

- Prometheus-Konfiguration vertiefen
- Grafana-Dashboards erstellen
- Visualisierung von CPU, RAM, Netzwerk
- Monitoring-Alarmierung vorbereiten
